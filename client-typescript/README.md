# @bytepunx/signet-client (TypeScript / Node)

Node.js gRPC client for [signet](https://github.com/bytepunx/signet), generated from
the schema in the mono-repo's [`proto/`](../proto) via
[ts-proto](https://github.com/stephenh/ts-proto), which `buf generate` reads as a directory (see `buf.gen.yaml`).

**Status:** implemented — connection helpers for both bearer-token (admin) access and SPIFFE
mTLS (workload) access with [SVID rotation](#svid-rotation), plus in-memory coordinated-restart
support (`watchBundle`/`acquireLock`/`waitForRestart`), mirroring the [Go client](../client-go).

```text
npm install @bytepunx/signet-client
```

Published to [npm](https://www.npmjs.com/package/@bytepunx/signet-client) with provenance by
[`release-client-typescript.yml`](../.github/workflows/release-client-typescript.yml) when a
tag of the form `client-typescript/vX.Y.Z` is pushed (`client-typescript/vX.Y.Z-suffix` makes a
pre-release, published under the `next` dist-tag). The workflow sets the package version from
the tag, builds, tests, publishes, and creates the GitHub Release with the tag annotation as
its notes.

Publishing uses npm trusted publishing (OIDC, no stored token). npmjs.com must name repository
`bytepunx/signet` and workflow `release-client-typescript.yml` as the package's trusted
publisher. It needs npm 11.5.1 or later, so the workflow installs a pinned npm.

## Regenerating stubs

```text
buf generate
```

Reads `signet/v1` and `admin/v1` from `../proto/proto` and regenerates
`src/gen`, which is committed (matching the [Go client](../client-go)'s `gen/` — this package now
has real code depending on it, so it's tracked rather than gitignored like the
not-yet-implemented clients). Commit the regenerated `src/gen`.

## Usage

### Operator access (AdminService/GitOpsService, bearer token)

```ts
import { dialAdmin } from "@bytepunx/signet-client";

const admin = dialAdmin({ address: "localhost:8444", token });
const status = await new Promise((resolve, reject) =>
  admin.status({}, (err, resp) => (err ? reject(err) : resolve(resp))),
);
admin.close();
```

Loopback addresses (the documented `kubectl port-forward` workflow) use plaintext by
default; every other address is upgraded to TLS automatically using the system trust store,
or the CA in `caPem` if provided. `forceTLS` requests TLS even for a loopback address —
matching the Go client's `DialAdmin` exactly. The bearer token is injected via a grpc-js
*interceptor* rather than composed call credentials: grpc-js's insecure channel credentials
explicitly refuse to compose with call credentials ("Cannot compose insecure credentials"),
which would otherwise break the plaintext-loopback dev workflow that Go's client supports via
`PerRPCCredentials.RequireTransportSecurity() == false`. See `authInterceptor` in
`src/client.ts`.

`plaintext: true` forces insecure transport credentials even for a **non-loopback** address,
bypassing the loopback heuristic entirely (bytepunx/signet-clients#32). This is required once
signet exposes a real in-cluster admin listener (bytepunx/signet#19): dialing that Service by
its cluster-DNS name is a non-loopback address, but the listener is intentionally still
plaintext-behind-bearer-token, not TLS-terminated — without `plaintext`, the loopback
heuristic would pick TLS and the handshake would fail immediately ("wrong version number")
against a server that never speaks TLS on that listener. Per-RPC bearer-token authentication
is unaffected either way. `plaintext` is mutually exclusive with `forceTLS` and with a
non-empty `caPem`; `dialAdmin`/`gitOpsClient`/`adminChannelCredentials` throw if either
combination is requested. Matches the Go client's `DialAdmin` `plaintext` parameter exactly.

```ts
const admin = dialAdmin({ address: "signet-admin.signet.svc.cluster.local:8444", token, plaintext: true });
```

#### Encrypting a secret value for `SyncBundle`/`TriggerSync` (`encryptForSecret`)

signetd never encrypts secrets on a caller's behalf — `SyncBundle`/`TriggerSync` both require
content that is already real [SOPS](https://github.com/getsops/sops) ciphertext (signet's
documented trust model is "only SOPS ciphertext leaves the operator's machine"). `encryptForSecret`
produces that ciphertext client-side: a SOPS-encrypted YAML document holding a single `value` field,
encrypted to one age (X25519) recipient — normally the key returned by
`AdminService.GetSOPSPublicKey` (bytepunx/signet-clients#49).

```ts
import { encryptForSecret, dialAdmin } from "@bytepunx/signet-client";

const admin = dialAdmin({ address: "localhost:8444", token });
const { publicKey } = await new Promise((resolve, reject) =>
  admin.getSopsPublicKey({}, (err, resp) => (err ? reject(err) : resolve(resp))),
);

const content = await encryptForSecret(publicKey, "s3cr3t-api-key");
// `content` is now ready to hand to SyncBundle/TriggerSync as an encrypted secret's contents.
```

This is a from-scratch implementation of the narrow slice of the SOPS envelope format this
package needs, built on [`age-encryption`](https://www.npmjs.com/package/age-encryption) (the
official TypeScript port of age) — no npm package implements the real SOPS format (everything
under "sops" on npm is decrypt-only, or produces an incompatible custom format). Output is
verified to round-trip through the real `sops` binary; see `src/sopsEncrypt.test.ts`.

#### Patching a service's plain config (`GitOpsService.PatchServiceConfig`)

`SyncBundle`'s config path is a full-document replace — pushing a file covering only the
tenant/field you care about silently drops every other entry the live document already has.
`PatchServiceConfig` applies an [RFC 6902](https://www.rfc-editor.org/rfc/rfc6902) JSON Patch
atomically server-side instead, so a caller never needs to read the current document just to
add or remove one entry (bytepunx/signet#38). `jsonPatchAppend`/`jsonPatchAdd`/
`jsonPatchReplace`/`jsonPatchRemove`/`jsonPatchTest` build the `{op, path, from, value}` shape
by hand-writing it out at every call site:

```ts
import { gitOpsClient, jsonPatchAppend } from "@bytepunx/signet-client";

const gitops = gitOpsClient({ address: "signet-admin.signet.svc.cluster.local:8444", token, plaintext: true });

await new Promise((resolve, reject) =>
  gitops.patchServiceConfig(
    {
      namespace: "authstar",
      service: "portcullis",
      operations: [
        // "/-" appends without needing to know the array's current length.
        jsonPatchAppend("/tenants/acme/sessionKeyGenerations", { version: 2, effectiveFrom: new Date().toISOString() }),
      ],
    },
    (err, resp) => (err ? reject(err) : resolve(resp)),
  ),
);
```

Fails `NotFound` if no config document exists yet for `namespace`/`service` — this RPC only
mutates an existing document (use `SyncBundle` or git sync to create the initial one). The whole
patch either fully applies or fails with no partial effect; `jsonPatchTest` is useful as a
concurrency guard (assert an array entry hasn't changed since you last read it, rather than
silently overwriting or removing the wrong one).

### Workload access (SecretsService, SPIFFE mTLS)

```ts
import { dialWorkload } from "@bytepunx/signet-client";

const { client, close } = await dialWorkload({
  address: "signet.internal:8443",
  workloadSocket: "unix:///run/spire/sockets/agent.sock",
  trustDomain: "example.org",
});
try {
  const resp = await new Promise((resolve, reject) =>
    client.getSecret({ namespace: "default", service: "example", name: "api-key" }, (err, r) =>
      err ? reject(err) : resolve(r),
    ),
  );
} finally {
  close();
}
```

`dialWorkload` retries automatically — no opt-in required — if the Workload API reports "no
identity issued" before it can hand back a connection (bytepunx/signet-clients#33). SPIRE's
controller-manager reconciles a brand-new pod's SPIFFE identity registration reactively, off
the pod's own creation event, and that registration takes a few seconds to propagate from
there to the node-local SPIRE agent `dialWorkload` dials over `workloadSocket`. A
freshly-created pod's very first `dialWorkload` call — a Job's is the sharpest case, since a
Job has no prior pod that might have already won this race for the same ServiceAccount — can
lose it outright and see "no identity issued" even though the identity shows up moments
later. This is the same race first hit (and hand-rolled around) in
[bytepunx/kluster](https://github.com/bytepunx/kluster)'s RabbitMQ credential-provisioning
Job; the fix now lives here instead, matching the [Go client](../client-go)'s `DialWorkload`.

The retry makes up to 5 attempts total — the initial attempt plus up to 4 retries — backing
off 1s, 2s, 4s, 8s between them. Only the "no identity issued" failure (a `PERMISSION_DENIED`
status from the Workload API) is retried: every other error (a bad `workloadSocket`, a
malformed `trustDomain`, a genuine authorization problem once identity issuance is actually
broken rather than merely delayed, ...) is returned to the caller immediately, unretried, so
this never masks a real misconfiguration as a transient blip. See `retryUntilIdentityIssued`
and `isNoIdentityIssuedErr` in `src/identity-retry.ts`.

#### SVID rotation

SPIRE replaces a workload's SVID before it expires. A dialed client follows those
replacements until you call `close()`. It never uses a certificate that has expired.

- The client holds the Workload API's `FetchX509SVID` stream open and keeps the latest
  certificate, key, and trust bundle.
- Each new SVID gets its own connection. New calls use it at once. The connection before it
  closes when its calls end.
- A connection ends when the client's SVID or the server's certificate expires, whichever
  comes first. The client counts a certificate as expired one second early.
- With no unexpired SVID, every call fails with `UNAVAILABLE` and nothing connects.
- An SVID that arrives already expired is refused.
- If the stream ends or fails, the last good SVID stays in use until it expires, never after.
  The client reopens the stream after 1s, 2s, 4s, then every 8s.
- An update that cannot be used, such as one with no SVID or a key that does not match, is
  discarded. The last good one stays until it expires.
- `close()` closes the channel and ends the stream. Calling it twice is safe.
- Once the first SVID has arrived, neither the stream nor its retries keep the process alive.
  A script that never calls `close()` still exits.

The library logs nothing. Pass `onError` to learn why rotation is failing. It must not throw.

```ts
const { client, close } = await dialWorkload({
  address: "signet.internal:8443",
  trustDomain: "example.org",
  onError: (err) => log.warn("signet SVID rotation failing", err),
});
```

These rules are the client's own. signet's server also closes a connection when the client
certificate on it expires.

##### Calls and streams that outlive a certificate

A call or stream stays on the connection it started on. Whatever is still running when that
connection's certificate expires fails with `UNAVAILABLE`. SPIRE replaces an SVID about
halfway through its life, so a stream opened just before a rotation has about half the SVID's
lifetime left.

- `watchBundle` opens a new stream by itself, after its backoff. A change made in that gap is
  signalled when the new stream opens (see
  [Coordinated restarts](#coordinated-restarts-no-process-host-no-environment-injection)).
- A restart lock is lost: `lock.lost` resolves.
- A stream you open yourself ends with an error. Open it again.

`workloadSocket` defaults to the `SPIFFE_ENDPOINT_SOCKET` environment variable. It takes
`unix:///path`, `tcp://host:port`, `dns:host:port`, or `host:port`.

`dialWorkloadClient` connects any other generated grpc-js client the same way:

```ts
import { adminv1, dialWorkloadClient } from "@bytepunx/signet-client";

const { client, close } = await dialWorkloadClient(adminv1.GitOpsServiceClient, {
  address: "signet.internal:8443",
  trustDomain: "example.org",
});
```

`channelOptions` apply to every connection. A `channelOverride` or `channelFactoryOverride`
in them is ignored, since the client's channel is what rotates.

`workloadChannelCredentials` and `credentialsFromSVID`, in 0.9.0, are removed. Credentials
bound to your own channel cannot close a connection when its certificate expires. Use
`dialWorkloadClient` in place of both
([ADR-0003](../design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md)).

#### GitOpsService over the same workload identity (`dialWorkloadGitOps`)

signet's server accepts a workload's own SPIFFE identity — no admin bearer token needed — for
`SyncBundle`, `PatchServiceConfig`, and `GetSOPSPublicKey`, letting a workload self-service its
own bundle/config writes and fetch the active SOPS public key (bytepunx/signet#23, #38, #78).
Cross-namespace/service writes still require an explicit `CreatePolicy` grant from an operator.
Every other `GitOpsService` RPC, and all of `AdminService`, needs the bearer-token path above.

`dialWorkloadGitOps` is `dialWorkload` for `GitOpsServiceClient`, with the same rotation and
`close()`:

```ts
import { dialWorkloadGitOps } from "@bytepunx/signet-client";

const { client, close } = await dialWorkloadGitOps({
  address: "signet.internal:8443",
  workloadSocket: "unix:///run/spire/sockets/agent.sock",
  trustDomain: "example.org",
});
const resp = await new Promise((resolve, reject) =>
  client.getSopsPublicKey({}, (err, r) => (err ? reject(err) : resolve(r))),
);
close();
```

See `examples/gitops-workload/` for a runnable, CLI-driven version of the above.

#### The SPIFFE gap (please read before relying on this in production)

Go's client builds on [`go-spiffe`](https://github.com/spiffe/go-spiffe), the official SPIFFE
SDK, which rotates SVIDs and authorizes the server's SPIFFE ID. Nothing that mature exists for
Node. The one maintained candidate found, [`spiffe`](https://www.npmjs.com/package/spiffe)
([`depot/node-spiffe`](https://github.com/depot/node-spiffe)), is thin. This package uses it
for the Workload API messages and certificate parsing, and writes the rest itself:

- **The Workload API stream** (`src/workload-api.ts`): read over `node:http2`, so that holding
  it open does not keep the process alive
  ([ADR-0002](../design/adrs/0002-the-typescript-client-follows-the-spiffe-workload-api-stream-over-node-http2-so.md)).
- **Rotation** (`src/x509source.ts`, `src/rotating-channel.ts`): follows the stream, keeps one
  grpc-js connection per SVID, and ends each when a certificate on it expires
  ([ADR-0003](../design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md)).
- **Trust-domain authorization** (`authorizeTrustDomainMember` in `src/workload.ts`): rejects
  a server whose `URI:spiffe://...` subject alternative name is missing or in another trust
  domain, the same policy as `tlsconfig.AuthorizeMemberOf`.

This code is far younger than `go-spiffe`. Audit it before depending on it in production. On
2026-12-07 a dialed client was checked against a SPIRE 1.12.4 agent and a stand-in for
signet: it moved to new SVIDs with no failed call, cut a held call before its SVID expired,
connected nothing while the agent was down past the expiry, and recovered when it returned.
If that is not enough, two alternatives:

1. Terminate mTLS somewhere better-tested (an Envoy/SPIRE sidecar, for example) and have this
   client talk to that over already-established mTLS or plaintext-over-a-trusted-network.
2. Build your own `ChannelCredentials` however you trust (any Node TLS/SPIFFE tooling you've
   already vetted) and construct the client directly with the exported `secretsClient(address,
   credentials)` — `dialWorkload` is a convenience, not a requirement. Rotation and expiry are
   then yours to handle.

### Coordinated restarts (no process host, no environment injection)

`watchBundle`/`acquireLock`/`waitForRestart` let a service pull its own configuration
directly and in-memory, and safely coordinate a fleet-wide serialized restart when it
changes — without [kickr](https://github.com/bytepunx/kickr) (a process-host base image that
injects the bundle into a child process's environment) and without ever writing secrets to
the OS environment, where they'd be readable via `/proc/<pid>/environ` by anything sharing
the pod's PID namespace.

This library deliberately does **not**:
- spawn or supervise a child process — it's embedded directly in the process that's
  configuring itself from the bundle;
- write the bundle to environment variables, files, or anywhere outside memory;
- refetch the bundle after the lock is acquired — since there's no replacement process to
  hand it to, the *next* process instance (started fresh by Kubernetes after this one exits)
  fetches it during its own normal startup;
- call `process.exit()` anywhere — the caller decides when to actually terminate.

```ts
import { dialWorkload, waitForRestart } from "@bytepunx/signet-client";

const { client } = await dialWorkload({ address: "signet.internal:8443", trustDomain: "example.org" });

// Fetch once at startup, configure the app in memory.
const bundle = await new Promise((resolve, reject) =>
  client.getServiceBundle({ namespace: "default", service: "example" }, (err, r) =>
    err ? reject(err) : resolve(r),
  ),
);

// ... serve traffic ...

// Block until signet reports a change AND this replica holds the restart lock (at most one
// replica restarts at a time, fleet-wide).
const lock = await waitForRestart(
  client,
  "default",
  "example",
  30 /* lock TTL in seconds — must cover your graceful shutdown */,
  10_000 /* debounce in ms — absorb rapid successive changes */,
  { revision: bundle.revision } /* also signal a change made since the fetch above */,
);

// Do your own graceful shutdown: drain in-flight requests, close resources.

await lock.release(); // release the lock for the next waiting replica
process.exit(0); // Kubernetes restarts the pod; the new process fetches fresh config
```

The watch that `waitForRestart` starts stops when the call returns the lock or rejects. The
lock stays held until you release it, and your `signal` is not aborted. A watch you start
with `watchBundle` runs until its `signal` aborts.

A change made while the watch was closed is not lost. signet sends the bundle's revision when
a watch opens and with each change, and `watchBundle` signals a change when the revision on
reopening differs from the last one it saw. To also catch a change made between your
`getServiceBundle` and the first open, pass the fetched `bundle.revision` as the `revision`
option of `watchBundle` or `waitForRestart`: the first open then signals when its revision
differs. Without it, the first open signals nothing. A signet server older than the revision
returns none, so `bundle.revision` is empty and a change made while the watch was closed is then
not signalled.

`release()` half-closes the lock stream and waits up to one second for signet to end it, then
cancels the call, so it resolves even against an older signet server that never ends the
stream on a half-close (the lock is freed server-side once the call is cancelled). A cancel
after `release()` is not reported as loss. Likewise, aborting the `signal` of an
`acquireLock` that is still queued cancels the call, so it does not stay in the server's
queue and later get granted the lock.

`lock.lost` is a Promise that resolves with an `Error` if the lock is lost unexpectedly
(stream error, or the server closing the stream) before you call `release()` — never
settling at all after a clean `release()`, so it safely distinguishes loss from an
intentional release even if you attach a handler late. A `'lost'` event is also emitted on
the `Lock` (it's an `EventEmitter`) for consumers who prefer that idiom; both fire from the
same underlying state, at most once.

```ts
lock.lost.then((err) => log.warn("restart lock lost unexpectedly", err));
// or:
lock.on("lost", (err) => log.warn("restart lock lost unexpectedly", err));
```

Heartbeats are sent automatically at `ttlSeconds / 4` — **not** `ttlSeconds / 2` — matching
signet's documented convention that 4 consecutive missed heartbeats exhaust the TTL (see
[signet's restart-lock docs](https://github.com/bytepunx/signet/blob/main/docs/restart-lock.md));
this exact bug (heartbeating at `ttl/2`) was found and fixed in kickr, signet's existing
process-host client, which is why the Go and TypeScript clients both call it out explicitly.

`acquireLock`/`watchBundle`/`waitForRestart` all accept an optional `{ signal }` — a standard
`AbortSignal` — as their cancellation mechanism (the idiomatic Node/web-platform equivalent
of Go's `context.Context`).

See `examples/echo/` for a minimal end-to-end program (env-var configured, built as a
Docker image) used by the [signet-smoke-test](https://github.com/bytepunx/signet-smoke-test)
harness to verify this client against a real signet + SPIRE deployment, and
`examples/gitops-workload/` for a minimal, CLI-flag-configured program demonstrating
`dialWorkloadGitOps` (see "GitOpsService over the same workload identity" above).

## Testing

```text
npm run build && npm test
```

`npm test` runs `node --test dist/**/*.test.js` — Node's built-in test runner, against
compiled output. No signet or SPIRE instance is used. The restart, admin-client, and workload
suites run against hand-written fakes with no network connection (the restart ones mirror
`go/restart_test.go`'s `LockStream`/`WatchStream` pattern). The rotation suites use real Unix
sockets, TLS handshakes on localhost, and the fake Workload API and certificate authority in
`src/fake-workload-api.ts`.

- **`src/restart.test.ts`** — every case in `go/restart_test.go`, ported: `ttl <=
  0` rejected before opening any stream; `QUEUE_POSITION*` → `ACQUIRED` handoff; a stream
  error before `ACQUIRED` surfaces as a clear rejection; heartbeat interval is
  `ttlSeconds / 4`; `TTL_EXTENDED` updates the tracked expiry; lock loss is detectable and
  distinct from an intentional `release()` (via both the `lost` Promise and the `'lost'`
  event); `release()` is idempotent; `watchBundle` coalesces rapid successive changes into
  one pending signal; `watchBundle` reconnects with backoff after a stream error and
  eventually delivers a change; a reopened watch with another bundle revision signals once, and
  the first revision, an unchanged one, and one already reported signal nothing; a watch
  seeded with the fetched revision signals once when its first open differs, and not when it matches. Plus cases
  beyond the Go set: a failing (rejecting) `open()` is treated the same as a mid-stream error;
  `AbortSignal` cancellation while waiting to
  acquire a lock, and while watching for changes, is honored promptly rather than hanging;
  `waitForRestart` stops its watch when it returns the lock, which stays held, when acquiring
  the lock fails, and when its `signal` aborts, and opens none on a `signal` already aborted.
- **`src/client.test.ts`** — every case in `go/client_test.go`, ported:
  `isLoopbackHost` table; loopback-defaults-to-plaintext / non-loopback-requires-TLS /
  `forceTLS`-forces-TLS-on-loopback; empty/whitespace token rejected with a clear message;
  invalid CA PEM produces a clear parse error, not a raw OpenSSL exception (including a
  syntactically-present-but-malformed PEM block, which Go's suite doesn't separately cover).
  Plus `authInterceptor` coverage specific to this port's design (see the admin-access
  section above for why it exists), and the `plaintext` override coverage for
  bytepunx/signet-clients#32: overrides TLS on a non-loopback address, is a no-op (still
  plaintext) on loopback, leaves existing behavior unchanged when omitted, and is rejected
  when combined with `forceTLS` or `caPem`, at both the `adminTransportMode` and `dialAdmin`
  entry points.
- **`src/workload.test.ts`** — `authorizeTrustDomainMember` (the
  `tlsconfig.AuthorizeMemberOf` reimplementation) against hand-written fake certificates:
  accepts a matching trust domain, rejects a mismatched one, rejects a missing SPIFFE URI
  SAN, normalizes a `spiffe://` prefix, rejects malformed input up front; `derToPem`
  round-trip coverage; the identity-issuance retry coverage for
  bytepunx/signet-clients#33, porting every case in `go/client_test.go`'s retry suite:
  `isNoIdentityIssuedErr` classification (PERMISSION_DENIED in various shapes vs. other
  codes vs. non-RpcError values), `retryUntilIdentityIssued` succeeding immediately with no
  sleep, succeeding after a couple of retries with the right partial backoff, exhausting all
  `workloadDialMaxAttempts` (5) with the full 1s/2s/4s/8s schedule, and passing an unrelated
  error straight through unretried — all via a fake `sleep` injected in place of the default
  `setTimeout`-based one, so the full-schedule case runs in under a millisecond instead of
  ~15s; and `dialWorkload` wrapping a Workload API connection failure with a clear, prefixed
  error.
- **`src/rotation.test.ts`** — against real handshakes: static credentials from one SVID are
  refused after it expires; channels from `dialWorkload` and `dialWorkloadGitOps` move to each
  new SVID and keep working; calls in flight survive a rotation and are cut off before the old
  certificate expires; with no new SVID nothing is sent or connected; an expired SVID is never
  presented; the server certificate's expiry renews the connection; a channel keeps working,
  and reports why, while the Workload API is down; `close()` and a failed dial leave no stream
  open; a process that never closes still exits.
- **`src/x509source.test.ts`** — rotation reaching listeners, unusable and expired updates, an
  expired SVID being withheld, reconnect backoff, and `close()`, against an in-memory Workload
  API; then the `node:http2` stream reader against real sockets.
- **`src/jsonpatch.test.ts`** and **`src/sopsEncrypt.test.ts`** — the JSON Patch builders and
  `encryptForSecret`. The cases that need the `sops` binary are skipped without it.

The two timing-sensitive tests that must observe real elapsed time (the default heartbeat
interval, and one coalescing test) use real timers and take ~200ms–1.3s each; every
reconnect/backoff test overrides `backoffMinMs`/`backoffMaxMs` to keep the suite fast without
weakening what's asserted about the default (1s, doubling, capped at 30s) production
behavior — that shape is exercised structurally, not by waiting out the real default backoff
in every case.
