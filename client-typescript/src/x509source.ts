// X509Source keeps this workload's SVID current, the counterpart of the Rust
// crate's X509Source and go-spiffe's: it follows the Workload API's
// FetchX509SVID stream for its whole life and hands every rotation to grpc-js
// as an experimental.CertificateProvider, so each new TLS handshake presents
// the SVID that is current then.
//
// The stream is read with node:http2 rather than the `spiffe` client. `spiffe`
// runs on grpc-js, which keeps the process alive for as long as any call is
// open, with no way to opt out: a source that never ends its stream would stop
// every short-lived script from exiting. `spiffe` still supplies the messages.
//
// This module and workload.js import each other; neither uses the other's
// bindings until a function is called, so the cycle is safe.
import { connect as connectHttp2, type IncomingHttpHeaders } from "node:http2";
import { connect as connectSocket, type NetConnectOpts } from "node:net";
import { setTimeout as delay } from "node:timers/promises";
import { createSecureContext } from "node:tls";
import { type experimental, status } from "@grpc/grpc-js";
import { parseCertificateBundle, type X509SVID, X509SVIDResponse } from "spiffe";
import { asError } from "./errors.js";
import { derToPem, retryUntilIdentityIssued, workloadDialBackoffMs } from "./workload.js";

/** One message of the FetchX509SVID stream: the workload's SVIDs, the default one first. */
export interface X509SVIDUpdate {
  svids: X509SVID[];
}

/** Opens one FetchX509SVID stream, which ends when signal aborts. */
export type X509SVIDStream = (signal: AbortSignal) => AsyncIterable<X509SVIDUpdate>;

export interface X509SourceOptions {
  /** Told why the stream ended or an update was unusable; the last good SVID stays in use. Must not throw. */
  onError?: (err: Error) => void;
  /** Waits between attempts, rejecting when signal aborts; the default does not keep the process alive. */
  sleep?: (ms: number, signal: AbortSignal) => Promise<void>;
}

/** An SVID, its key, and its trust bundle in the PEM form TLS takes. */
export interface SVIDPem {
  certificate: Buffer;
  privateKey: Buffer;
  caCertificate: Buffer;
}

/** Converts an SVID from the Workload API's DER to PEM. */
export function svidToPem(svid: X509SVID): SVIDPem {
  return {
    certificate: Buffer.from(parseCertificateBundle(svid.x509Svid).toString("pem-chain")),
    privateKey: Buffer.from(derToPem(svid.x509SvidKey, "PRIVATE KEY")),
    caCertificate: Buffer.from(parseCertificateBundle(svid.bundle).toString("pem-chain")),
  };
}

/** A grpc-js certificate provider fed by the Workload API until close() is called. */
export class X509Source implements experimental.CertificateProvider {
  private latest!: SVIDPem;
  private readonly caListeners = new Set<experimental.CaCertificateUpdateListener>();
  private readonly identityListeners = new Set<experimental.IdentityCertificateUpdateListener>();
  private readonly closing = new AbortController();
  private readonly sleep: (ms: number) => Promise<void>;

  private constructor(
    private readonly stream: X509SVIDStream,
    private readonly options: X509SourceOptions,
  ) {
    const sleep = options.sleep ?? ((ms, signal) => delay(ms, undefined, { ref: false, signal }));
    this.sleep = (ms) => sleep(ms, this.closing.signal);
  }

  /**
   * Resolves once the first SVID has arrived, retrying "no identity issued" as
   * retryUntilIdentityIssued does, and keeps the process alive only until then.
   */
  static async open(stream: X509SVIDStream, options: X509SourceOptions = {}): Promise<X509Source> {
    const source = new X509Source(stream, options);
    const keepAlive = setInterval(() => {}, 1 << 30);
    try {
      const updates = await retryUntilIdentityIssued(() => source.subscribe(), source.sleep);
      void source.follow(updates);
      return source;
    } catch (err) {
      source.close();
      throw err;
    } finally {
      clearInterval(keepAlive);
    }
  }

  /** Adds listener and gives it the current trust bundle at once. */
  addCaCertificateListener(listener: experimental.CaCertificateUpdateListener): void {
    this.caListeners.add(listener);
    listener({ caCertificate: this.latest.caCertificate });
  }

  removeCaCertificateListener(listener: experimental.CaCertificateUpdateListener): void {
    this.caListeners.delete(listener);
  }

  /** Adds listener and gives it the current SVID and key at once. */
  addIdentityCertificateListener(listener: experimental.IdentityCertificateUpdateListener): void {
    this.identityListeners.add(listener);
    listener({ certificate: this.latest.certificate, privateKey: this.latest.privateKey });
  }

  removeIdentityCertificateListener(listener: experimental.IdentityCertificateUpdateListener): void {
    this.identityListeners.delete(listener);
  }

  /** Ends the stream and any pending retry. Idempotent. */
  close(): void {
    this.closing.abort();
  }

  /** Opens a stream and applies its first update. */
  private async subscribe(): Promise<AsyncIterator<X509SVIDUpdate>> {
    const updates = this.stream(this.closing.signal)[Symbol.asyncIterator]();
    try {
      const first = await updates.next();
      if (first.done) {
        throw new Error("workload API closed the stream without returning an SVID");
      }
      this.apply(first.value);
      return updates;
    } catch (err) {
      await updates.return?.();
      throw err;
    }
  }

  private async follow(updates: AsyncIterator<X509SVIDUpdate>): Promise<void> {
    let current: AsyncIterator<X509SVIDUpdate> | undefined = updates;
    while (current) {
      try {
        for (let next = await current.next(); !next.done; next = await current.next()) {
          try {
            this.apply(next.value);
          } catch (err) {
            this.report(err);
          }
        }
        this.report(new Error("workload API closed the stream"));
      } catch (err) {
        this.report(err);
      }
      current = await this.resubscribe();
    }
  }

  /** Retries, backing off, until a stream delivers an SVID; undefined once closed. */
  private async resubscribe(): Promise<AsyncIterator<X509SVIDUpdate> | undefined> {
    for (let attempt = 0; !this.closing.signal.aborted; attempt++) {
      try {
        await this.sleep(workloadDialBackoffMs[Math.min(attempt, workloadDialBackoffMs.length - 1)]);
        if (!this.closing.signal.aborted) {
          return await this.subscribe();
        }
      } catch (err) {
        this.report(err);
      }
    }
    return undefined;
  }

  /** Makes update's default SVID current, or throws and leaves the last one in place. */
  private apply(update: X509SVIDUpdate): void {
    const svid = update.svids[0];
    if (!svid) {
      throw new Error("workload API response contained no SVIDs");
    }
    if (svid.x509Svid.length === 0 || svid.x509SvidKey.length === 0 || svid.bundle.length === 0) {
      // TLS would take an empty bundle to mean the system's default roots.
      throw new Error("workload API response had an SVID without a certificate, key, or trust bundle");
    }
    const pem = svidToPem(svid);
    // Throws on a certificate or key TLS cannot use, or a pair that does not match.
    createSecureContext({ ca: pem.caCertificate, cert: pem.certificate, key: pem.privateKey });
    this.latest = pem;
    for (const listener of this.caListeners) {
      listener({ caCertificate: pem.caCertificate });
    }
    for (const listener of this.identityListeners) {
      listener({ certificate: pem.certificate, privateKey: pem.privateKey });
    }
  }

  private report(err: unknown): void {
    if (!this.closing.signal.aborted) {
      this.options.onError?.(asError(err));
    }
  }
}

/**
 * Reads FetchX509SVID from the Workload API at endpoint ("unix:///path" or
 * "tcp://host:port", by default SPIFFE_ENDPOINT_SOCKET) without keeping the
 * process alive. A failed call rejects with the gRPC status name in `code`.
 */
export function workloadApiStream(endpoint = process.env.SPIFFE_ENDPOINT_SOCKET): X509SVIDStream {
  if (!endpoint) {
    throw new Error("SPIFFE_ENDPOINT_SOCKET environment variable is not set");
  }
  const target = connectOptions(endpoint);
  return (signal) => fetchX509SVID(target, signal);
}

function connectOptions(endpoint: string): NetConnectOpts {
  if (endpoint.startsWith("unix:")) {
    return { path: endpoint.slice("unix:".length).replace(/^\/\/(?=\/)/, "") };
  }
  const { hostname, port } = new URL(`tcp://${endpoint.replace(/^(tcp|dns):\/*/, "")}`);
  if (port === "") {
    throw new Error(`SPIFFE workload API endpoint "${endpoint}" has no port`);
  }
  return { host: hostname.replace(/^\[|\]$/g, ""), port: Number(port) };
}

async function* fetchX509SVID(target: NetConnectOpts, signal: AbortSignal): AsyncGenerator<X509SVIDUpdate> {
  if (signal.aborted) return;
  const session = connectHttp2("http://localhost", { createConnection: () => connectSocket(target) });
  const cancel = () => session.destroy();
  signal.addEventListener("abort", cancel, { once: true });
  let connectionError: Error | undefined;
  try {
    session.on("error", (err) => (connectionError = err));
    session.unref();

    const stream = session.request({
      ":method": "POST",
      ":path": "/SpiffeWorkloadAPI/FetchX509SVID",
      "content-type": "application/grpc",
      te: "trailers",
      "workload.spiffe.io": "true",
    });
    let result: { code: number; detail: string } | undefined;
    const readStatus = (headers: IncomingHttpHeaders) => {
      if (headers["grpc-status"] !== undefined) {
        result = { code: Number(headers["grpc-status"]), detail: String(headers["grpc-message"] ?? "") };
      }
    };
    stream.on("response", readStatus);
    stream.on("trailers", readStatus);
    // The request message has no fields: an uncompressed gRPC frame of length 0.
    stream.end(Buffer.alloc(5));

    // gRPC frames each message with a compression flag and a 4-byte length.
    let buffered: Buffer = Buffer.alloc(0);
    for await (const chunk of stream) {
      buffered = Buffer.concat([buffered, chunk as Buffer]);
      while (buffered.length >= 5 && buffered.length >= 5 + buffered.readUInt32BE(1)) {
        const end = 5 + buffered.readUInt32BE(1);
        if (buffered[0] !== 0) {
          throw new Error("workload API sent a compressed message, which was not asked for");
        }
        yield X509SVIDResponse.fromBinary(buffered.subarray(5, end));
        buffered = buffered.subarray(end);
      }
    }

    if (!result) {
      throw new Error("workload API ended the stream without a gRPC status");
    }
    if (result.code !== status.OK) {
      const code = status[result.code];
      throw Object.assign(new Error(`${code}: ${result.detail}`), { code });
    }
  } catch (err) {
    throw connectionError ?? err;
  } finally {
    signal.removeEventListener("abort", cancel);
    session.destroy();
  }
}
