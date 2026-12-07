// RotatingChannel is the grpc-js Channel of a dialed workload client. It holds
// one underlying channel, and so one connection, per SVID: each new SVID takes
// the traffic as it arrives, and the connection made with the one before closes
// once its calls have ended. No call is sent or carried once either end's
// certificate has expired: what is still running then is cut off, and with no
// unexpired SVID a call fails without connecting.
import type { PeerCertificate } from "node:tls";
import {
  Channel,
  type ChannelInterface,
  type ChannelOptions,
  connectivityState,
  credentials,
  Metadata,
  status,
} from "@grpc/grpc-js";
import type { CheckServerIdentityCallback } from "./workload.js";
import { type Identity, usableUntil, type X509Source } from "./x509source.js";

type Call = ReturnType<ChannelInterface["createCall"]>;
type ChannelzRef = ReturnType<ChannelInterface["getChannelzRef"]>;

const longestTimerMs = 2 ** 31 - 1;

/** The underlying channel of one identity. */
interface Generation {
  readonly identity: Identity;
  readonly channel: Channel;
  /** Calls made on it that have not ended. */
  readonly calls: Set<Call>;
  /** From this moment it carries nothing, for the reason expiry gives. */
  until: number;
  expiry: string;
  timer?: NodeJS.Timeout;
  shut: boolean;
}

export class RotatingChannel implements ChannelInterface {
  /** Takes new calls; undefined while there is no unexpired SVID, and once closed. */
  private current: Generation | undefined;
  /** The current generation and those replaced while they still had calls. */
  private readonly generations = new Set<Generation>();
  /** Connectivity watchers waiting for an SVID. */
  private readonly waiting = new Set<() => void>();
  private channelzRef!: ChannelzRef;
  private closed = false;
  private readonly unsubscribe: () => void;

  /** Closing the channel closes source. */
  constructor(
    private readonly target: string,
    private readonly options: ChannelOptions,
    private readonly source: X509Source,
    private readonly checkServerIdentity: CheckServerIdentityCallback,
    private readonly onError?: (err: Error) => void,
  ) {
    const identity = source.current;
    if (!identity) {
      throw new Error("signet: the SVID expired before it could be used");
    }
    this.current = this.open(identity);
    this.unsubscribe = source.onChange((next) => this.rotate(next));
  }

  createCall(...args: Parameters<ChannelInterface["createCall"]>): Call {
    if (this.closed) {
      throw new Error("Channel has been shut down");
    }
    const generation = this.usable();
    if (!generation) {
      return refusedCall(this.target, "signet: SVID expired and the Workload API has sent no new one");
    }
    return this.track(generation, generation.channel.createCall(...args));
  }

  close(): void {
    if (this.closed) return;
    this.closed = true;
    this.unsubscribe();
    this.source.close();
    this.current = undefined;
    for (const generation of this.generations) {
      // As grpc closes a channel: queued calls are cancelled, sent ones finish,
      // and the expiry timer stays to cut off any still running then.
      if (generation.calls.size === 0) this.dispose(generation);
      else this.shut(generation);
    }
    this.wake();
  }

  getTarget(): string {
    return this.current?.channel.getTarget() ?? this.target;
  }

  getConnectivityState(tryToConnect: boolean): connectivityState {
    if (this.closed) return connectivityState.SHUTDOWN;
    const generation = this.usable();
    return generation ? generation.channel.getConnectivityState(tryToConnect) : connectivityState.TRANSIENT_FAILURE;
  }

  watchConnectivityState(
    currentState: connectivityState,
    deadline: Date | number,
    callback: (error?: Error) => void,
  ): void {
    if (this.closed) {
      throw new Error("Channel has been shut down");
    }
    const generation = this.usable();
    if (generation) {
      generation.channel.watchConnectivityState(currentState, deadline, callback);
      return;
    }
    if (currentState !== connectivityState.TRANSIENT_FAILURE) {
      process.nextTick(callback);
      return;
    }
    let timer: NodeJS.Timeout | undefined;
    const wake = () => {
      clearTimeout(timer);
      this.waiting.delete(wake);
      process.nextTick(callback);
    };
    if (deadline !== Infinity) {
      const ms = Math.min(Math.max(0, Number(deadline) - Date.now()), longestTimerMs);
      timer = setTimeout(() => {
        this.waiting.delete(wake);
        callback(new Error("Deadline passed without connectivity state change"));
      }, ms);
    }
    this.waiting.add(wake);
  }

  getChannelzRef(): ChannelzRef {
    return this.channelzRef;
  }

  private open(identity: Identity): Generation {
    const channel = new Channel(
      this.target,
      credentials.createSsl(identity.caCertificate, identity.privateKey, identity.certificate, {
        checkServerIdentity: (host, cert) => this.verifyServer(generation, host, cert),
      }),
      // A pool of its own, or grpc-js would reuse another generation's connection.
      { ...this.options, "grpc.use_local_subchannel_pool": 1 },
    );
    const generation: Generation = {
      identity,
      channel,
      calls: new Set(),
      until: usableUntil(identity.notAfter),
      expiry: `SVID expired at ${identity.notAfter.toISOString()}`,
      shut: false,
    };
    this.generations.add(generation);
    this.channelzRef = channel.getChannelzRef();
    this.arm(generation);
    return generation;
  }

  private rotate(identity: Identity): void {
    if (this.closed) return;
    const replaced = this.current;
    this.current = this.open(identity);
    if (replaced && replaced.calls.size === 0) this.dispose(replaced);
    this.wake();
  }

  /** Runs during each handshake: refuses an expired server and bounds the connection's life by its expiry. */
  private verifyServer(generation: Generation, host: string, cert: PeerCertificate): Error | undefined {
    const refused = this.checkServerIdentity(host, cert);
    if (refused) return refused;
    const until = usableUntil(new Date(cert.valid_to));
    // Written so that a date that does not parse is refused too.
    if (!(Date.now() < until)) {
      return new Error(`signet: server certificate expired at ${cert.valid_to}`);
    }
    if (until < generation.until && this.generations.has(generation)) {
      generation.until = until;
      generation.expiry = `server certificate expired at ${cert.valid_to}`;
      this.arm(generation);
    }
    return undefined;
  }

  /** The current generation, after expiring it if its time has passed and its timer has not yet fired. */
  private usable(): Generation | undefined {
    if (this.current && Date.now() >= this.current.until) this.expire(this.current);
    return this.current;
  }

  /** Whether generation may still send and receive; if not, it is expired now. */
  private carries(generation: Generation): boolean {
    if (Date.now() < generation.until) return true;
    this.expire(generation);
    return false;
  }

  private arm(generation: Generation): void {
    clearTimeout(generation.timer);
    const ms = Math.min(Math.max(0, generation.until - Date.now()), longestTimerMs);
    generation.timer = setTimeout(() => {
      if (Date.now() < generation.until) this.arm(generation);
      else this.expire(generation);
    }, ms).unref();
  }

  /** Cuts off the generation's calls and closes its connection. */
  private expire(generation: Generation): void {
    if (!this.generations.has(generation)) return;
    const wasCurrent = this.current === generation;
    if (wasCurrent) this.current = undefined;
    for (const call of generation.calls) {
      call.cancelWithStatus(status.UNAVAILABLE, `signet: ${generation.expiry}`);
    }
    generation.calls.clear();
    // Replaced before the old one is shut, so its connectivity watchers move on.
    if (wasCurrent) this.renew(generation.identity);
    this.dispose(generation);
  }

  /** A new connection on identity when only the server's certificate expired. */
  private renew(identity: Identity): void {
    if (Date.now() < usableUntil(identity.notAfter)) {
      this.current = this.open(identity);
      return;
    }
    this.onError?.(
      new Error(
        `signet: SVID expired at ${identity.notAfter.toISOString()} and the Workload API has sent no new one; calls fail until it does`,
      ),
    );
  }

  private track(generation: Generation, call: Call): Call {
    generation.calls.add(call);
    const start = call.start.bind(call);
    const send = call.sendMessageWithContext.bind(call);
    call.start = (metadata, listener) => {
      // An interceptor may hold a call back until after the expiry. grpc-js
      // reports no status to a call cancelled before it starts, so report it here.
      if (!this.carries(generation)) {
        fail(listener, `signet: ${generation.expiry}`);
        return;
      }
      start(metadata, {
        onReceiveMetadata: (received) => listener.onReceiveMetadata(received),
        onReceiveMessage: (message) => {
          if (this.carries(generation)) listener.onReceiveMessage(message);
        },
        onReceiveStatus: (result) => {
          this.finished(generation, call);
          listener.onReceiveStatus(result);
        },
      });
    };
    // Checked at every message too: a stalled event loop can run a write before the timer.
    call.sendMessageWithContext = (context, message) => {
      if (this.carries(generation)) send(context, message);
      else drop(context);
    };
    return call;
  }

  private finished(generation: Generation, call: Call): void {
    generation.calls.delete(call);
    if (generation !== this.current && generation.calls.size === 0 && this.generations.has(generation)) {
      this.dispose(generation);
    }
  }

  private dispose(generation: Generation): void {
    clearTimeout(generation.timer);
    this.generations.delete(generation);
    this.shut(generation);
  }

  private shut(generation: Generation): void {
    if (generation.shut) return;
    generation.shut = true;
    generation.channel.close();
  }

  private wake(): void {
    for (const waiter of this.waiting) waiter();
  }
}

/** Ends a call that is not to be sent. */
function fail(listener: Parameters<Call["start"]>[1], details: string): void {
  process.nextTick(() => listener.onReceiveStatus({ code: status.UNAVAILABLE, details, metadata: new Metadata() }));
}

/** Discards a write, still running its callback as grpc-js does for a write that fails. */
function drop(context: Parameters<Call["sendMessageWithContext"]>[0]): void {
  process.nextTick(() => context.callback?.());
}

/** A call that fails with UNAVAILABLE without ever reaching a connection. */
function refusedCall(peer: string, details: string): Call {
  return {
    start: (_metadata, listener) => fail(listener, details),
    sendMessageWithContext: drop,
    startRead: () => {},
    halfClose: () => {},
    cancelWithStatus: () => {},
    setCredentials: () => {},
    getPeer: () => peer,
    getCallNumber: () => -1,
    getAuthContext: () => null,
  };
}
