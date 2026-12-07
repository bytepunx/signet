// Retry of the SPIFFE identity-registration race (bytepunx/signet-clients#33):
// SPIRE registers a brand-new pod's identity reactively, and it reaches the
// local agent a few seconds later, so a pod's first fetch can find none.
import { errMessage } from "./errors.js";

/**
 * workloadDialBackoffMs is the wait, in milliseconds, before each retry
 * dialWorkload makes after the Workload API reports "no identity issued"
 * (see retryUntilIdentityIssued's doc comment): 1s, 2s, 4s, 8s —
 * exponential, doubling each time and capped at 8s. This is the exact
 * schedule verified working in a real downstream consumer that hit this
 * race (bytepunx/signet-clients#33 — bytepunx/kluster's RabbitMQ
 * credential-provisioning Job, which retries its own dial 5 times total
 * with this identical backoff, and the Go client's workloadDialBackoff),
 * so workloadDialBackoffMs.length retries are made beyond the initial
 * attempt — workloadDialMaxAttempts total — with a worst case of roughly
 * 15s of waiting before dialWorkload gives up.
 */
export const workloadDialBackoffMs: readonly number[] = [1000, 2000, 4000, 8000];

/**
 * workloadDialMaxAttempts is the total number of identity-readiness probes
 * dialWorkload makes (the initial attempt plus workloadDialBackoffMs.length
 * retries) before giving up.
 */
export const workloadDialMaxAttempts = workloadDialBackoffMs.length + 1;

/**
 * Default sleep implementation used by retryUntilIdentityIssued between
 * retries. Exposed as a parameter (not hardcoded) purely so tests can
 * inject a fake that resolves instantly instead of waiting out the real
 * schedule — mirroring the Go client's retryUntilIdentityIssued, which
 * takes an injectable `sleep func(context.Context, time.Duration) bool`
 * for the identical reason.
 */
function defaultSleep(ms: number): Promise<void> {
  return new Promise((resolve) => {
    const timer = setTimeout(resolve, ms);
    timer.unref?.();
  });
}

/**
 * isNoIdentityIssuedErr reports whether err is the SPIFFE Workload API's
 * "no identity issued" failure: PermissionDenied from FetchX509SVID, which
 * workloadApiStream rejects with as `code: "PERMISSION_DENIED"`. It matches on
 * the code alone, the stable part of the contract across SPIRE versions, as the
 * Go client does.
 */
export function isNoIdentityIssuedErr(err: unknown): boolean {
  return typeof err === "object" && err !== null && "code" in err && (err as { code: unknown }).code === "PERMISSION_DENIED";
}

/**
 * retryUntilIdentityIssued calls probe until it succeeds, waiting per
 * workloadDialBackoffMs (via sleep, which tests replace) while it fails with
 * isNoIdentityIssuedErr. Any other error is thrown at once; after
 * workloadDialMaxAttempts it throws an error naming the last failure. X509Source
 * wraps its first FetchX509SVID in it.
 */
export async function retryUntilIdentityIssued<T>(
  probe: () => Promise<T>,
  sleep: (ms: number) => Promise<void> = defaultSleep,
): Promise<T> {
  let lastErr: unknown;
  for (let attempt = 0; attempt < workloadDialMaxAttempts; attempt++) {
    try {
      return await probe();
    } catch (err) {
      lastErr = err;
      if (!isNoIdentityIssuedErr(err)) {
        throw err;
      }
      if (attempt === workloadDialBackoffMs.length) {
        break;
      }
      await sleep(workloadDialBackoffMs[attempt]);
    }
  }
  throw new Error(`no identity issued after ${workloadDialMaxAttempts} attempts: ${errMessage(lastErr)}`);
}
