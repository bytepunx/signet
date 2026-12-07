// X509Source keeps this workload's SVID current, the counterpart of the Rust
// crate's X509Source and go-spiffe's: it follows a FetchX509SVID stream for its
// whole life and tells its listeners of each new identity. It never hands out an
// expired one. The stream is injected; workload-api.ts reads the real one.
import { X509Certificate } from "node:crypto";
import { setTimeout as delay } from "node:timers/promises";
import { createSecureContext } from "node:tls";
import { asError } from "./errors.js";
import { retryUntilIdentityIssued, workloadDialBackoffMs } from "./identity-retry.js";
import { type SVIDPem, svidToPem } from "./pem.js";
import type { X509SVIDStream, X509SVIDUpdate } from "./workload-api.js";

export interface X509SourceOptions {
  /** Told why the stream ended or an update was unusable; the last good SVID stays until it expires. Must not throw. */
  onError?: (err: Error) => void;
  /** Waits between attempts, rejecting when signal aborts; the default does not keep the process alive. */
  sleep?: (ms: number, signal: AbortSignal) => Promise<void>;
}

/** An SVID, its key, and its trust bundle, with the moment its certificate expires. */
export interface Identity extends SVIDPem {
  notAfter: Date;
}

/**
 * The moment, in epoch milliseconds, from which a certificate expiring at
 * notAfter is treated as expired: a second early, so that no handshake or
 * message is still on its way when it does.
 */
export function usableUntil(notAfter: Date): number {
  return notAfter.getTime() - 1000;
}

/** This workload's identity, followed from the Workload API until close() is called. */
export class X509Source {
  private latest!: Identity;
  private readonly listeners = new Set<(identity: Identity) => void>();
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

  /** The latest identity, or undefined once it has expired and none has replaced it. */
  get current(): Identity | undefined {
    return Date.now() < usableUntil(this.latest.notAfter) ? this.latest : undefined;
  }

  /** Calls listener with each identity that replaces the current one; returns how to stop. */
  onChange(listener: (identity: Identity) => void): () => void {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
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
    const notAfter = new Date(new X509Certificate(pem.certificate).validTo);
    // Written so that a date that does not parse is refused too.
    if (!(Date.now() < usableUntil(notAfter))) {
      throw new Error(`workload API sent an SVID that expired at ${notAfter.toISOString()}`);
    }
    if (this.latest && samePem(this.latest, pem)) {
      return;
    }
    this.latest = { ...pem, notAfter };
    for (const listener of this.listeners) {
      listener(this.latest);
    }
  }

  private report(err: unknown): void {
    if (!this.closing.signal.aborted) {
      this.options.onError?.(asError(err));
    }
  }
}

function samePem(a: SVIDPem, b: SVIDPem): boolean {
  return (
    a.certificate.equals(b.certificate) &&
    a.privateKey.equals(b.privateKey) &&
    a.caCertificate.equals(b.caCertificate)
  );
}
