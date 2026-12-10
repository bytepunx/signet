# signet-client (Rust)

Rust client for [signet](https://github.com/bytepunx/signet), generated from
the schema in the mono-repo's [`proto/`](../proto) via
[prost](https://github.com/tokio-rs/prost) + [tonic](https://github.com/hyperium/tonic),
with the same connection-helper and coordinated-restart layer as the
[Go client](../client-go) — see that package's `client.go`/`restart.go`/`README.md` for the
reference design this crate mirrors (idiomatically, not mechanically).

## Install

```text
cargo add signet-client
```

Published to [crates.io](https://crates.io/crates/signet-client) when a tag
`client-rust/vX.Y.Z` is pushed, by
[`release-client-rust.yml`](../.github/workflows/release-client-rust.yml). The `version` in
`Cargo.toml` is a placeholder: the workflow writes the tag's version before it publishes,
and the tag is the version. A tag with a pre-release suffix such as
`client-rust/v0.0.0-test` only runs `cargo publish --dry-run`. Operators cut the tag with
`flai release --pending`; see [the release runbook](../docs/operators/release.md). The
GitHub Release carries the notes, and `CHANGELOG.md` is history from the old release-please
setup.

## Regenerating stubs

```text
buf generate
```

Reads `signet/v1` and `admin/v1` from `../proto/proto` and regenerates
`src/gen` (gitignored — regenerate locally; CI regenerates fresh too).

## Usage

### Operator access (`AdminService`/`GitOpsService`, bearer token)

No optional feature required.

```rust
use signet_client::{admin_client, dial_admin};

let channel = dial_admin("localhost:8444", token, None, false, false).await?;
let mut admin = admin_client(channel);
let status = admin.status(signet_client::admin::v1::StatusRequest {}).await?;
```

`dial_admin` mirrors the Go client's `DialAdmin` exactly: loopback addresses (the
documented `kubectl port-forward` workflow) default to plaintext; every other address is
upgraded to TLS automatically using the system trust store, or the CA in `ca_pem` if
provided. Two boolean parameters override that heuristic, in opposite directions:
`force_tls` requests TLS even for a loopback address, and `plaintext` forces insecure
transport credentials even for a *non*-loopback address, bypassing the heuristic entirely.
`plaintext` exists for dialing a real in-cluster admin listener
([bytepunx/signet#19](https://github.com/bytepunx/signet/issues/19)) by its cluster-DNS
name — a non-loopback address that's nonetheless intentionally plaintext-behind-bearer-token
rather than TLS-terminated, so without `plaintext` the loopback heuristic would pick TLS and
the handshake would fail immediately ("wrong version number") — see
[bytepunx/signet-clients#32](https://github.com/bytepunx/signet-clients/issues/32).
Per-RPC bearer-token authentication is unaffected either way. `force_tls` and `plaintext`
are mutually exclusive with each other, and `plaintext` is mutually exclusive with a
non-empty `ca_pem`; `dial_admin` returns a specific `ClientError` variant for either
conflict rather than a generic one. An empty/whitespace-only token is rejected before any
connection attempt, and an invalid CA PEM bundle produces a specific parse error rather
than a generic one.

### Workload access (`SecretsService`, SPIFFE mTLS) — `spiffe-workload` feature

```text
cargo add signet-client --features spiffe-workload
```

```rust
use signet_client::dial_workload;
use signet_client::signet::v1::secrets_service_client::SecretsServiceClient;

let channel = dial_workload("signet.internal:8443",
    "unix:///run/spire/sockets/agent.sock", "example.org").await?;
let mut client = SecretsServiceClient::new(channel);
let resp = client.get_secret(signet_client::signet::v1::GetSecretRequest {
    namespace: "default".into(), service: "example".into(), name: "api-key".into(),
}).await?;
```

See `examples/getsecret.rs` and `examples/restart_on_change.rs` for complete runnable
examples (`cargo run --example getsecret --features spiffe-workload -- --help`-style
usage is documented in each file's header comment). `examples/echo.rs` (env-var-driven, no
CLI flags) is a container-native smoke-test fixture for the `bytepunx/signet-smoke-test`
Docker/Kubernetes harness — see `examples/echo/Dockerfile` and the header comment in
`echo.rs` for details; **test-only, do not run in production**.

**Retry on the SPIRE identity-propagation race.** `dial_workload` retries automatically —
no opt-in required, the function signature above is unchanged — if the Workload API reports
"no identity issued" before it can hand back a connection. SPIRE's controller-manager
reconciles a brand-new pod's SPIFFE identity registration reactively, off the pod's own
creation event, and that registration takes a few seconds to propagate to the node-local
SPIRE agent `dial_workload` talks to; a freshly-created pod's very first call — a
Kubernetes Job's is the sharpest case, since a Job has no prior pod that might have already
won this race for the same ServiceAccount — can lose it outright even though the identity
shows up moments later. `dial_workload` probes readiness with a single-shot
`WorkloadApiClient::fetch_x509_context` call (deliberately not `X509Source`'s own
constructor, which already retries transient failures forever with its own internal,
unbounded, unobservable backoff that would otherwise absorb this exact signal), retrying up
to 5 total attempts with 1s/2s/4s/8s backoff only when the failure is specifically "no
identity issued" — every other error is returned immediately, unretried. This is the exact
schedule verified working in a real downstream consumer that hit this race
(bytepunx/kluster's RabbitMQ credential-provisioning Job, which had to hand-roll the
identical retry loop before this was moved into the library) — see
[bytepunx/signet-clients#33](https://github.com/bytepunx/signet-clients/issues/33).

**A connection ends before either end's certificate expires.** Each connection
`dial_workload` makes carries nothing after one second before the earliest expiry of the
client's SVID and of the server's certificate chain, the trust anchor (taken from the trust
bundle) included, as [ADR-0009](../design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md)
sets for every workload client. A timer wakes the connection, and each read and write also
checks the wall clock, so a host that was suspended, or whose clock was set forward, ends it
too. The connection ends on whichever of the two clocks reaches that instant first, for reads
and writes alike, and stays ended, even if the wall clock is then set back. A later call
reconnects through the same `Channel`, with the SVID and the server's
certificate current then. No handshake is made with an expired SVID, nor with a server whose
certificate has expired, and the call that needed the connection fails with `UNAVAILABLE`.
A call or stream cut in flight surfaces as `UNKNOWN` (`h2 protocol error: error reading a
body from connection`): tonic gives an `h2` error with no HTTP/2 reason that code, and
`dial_workload` returns a plain `Channel`, so it cannot be mapped to `UNAVAILABLE`. A call
made before the end may have been carried out when its answer is cut, and one made just
after it, before the channel has noticed, can fail the same way once before it reconnects.
The connector does not resume TLS sessions, since a resumed handshake presents no
certificate to read the expiry from. A caller that builds a channel from the SVID itself gets
none of this.

**Status of the SPIFFE integration and a known gap.** Unlike the Erlang client (which has
no maintained protobuf/gRPC toolchain at all for its ecosystem — see `../erlang/README.md`
for that gap), Rust *does* have an actively-maintained SPIFFE Workload API client:
[`spiffe`](https://crates.io/crates/spiffe) (0.16, June 2026, part of the
[rust-spiffe](https://github.com/maxlambrecht/rust-spiffe) project, ~80 releases) plus its
companion [`spiffe-rustls`](https://crates.io/crates/spiffe-rustls) (0.7, June 2026) for
building an mTLS `rustls::ClientConfig` from a live `X509Source`, including a
`trust_domains(...)` authorizer that's the direct equivalent of Go's
`tlsconfig.AuthorizeMemberOf` — this is what `dial_workload` uses. So `dial_workload` is
fully implemented, not a documented gap like Erlang's codegen story. Two smaller,
honestly-stated limitations remain, both discovered while implementing this and neither
blocking (the restart-coordination logic — the more novel/valuable half of this library —
works against any caller-supplied `tonic::transport::Channel`, SPIFFE or not):

- **No live end-to-end verification.** Nothing in this crate is tested against a live
  signet server or SPIRE agent (see "Testing" below), by design. The connector, the custom
  `tower::Service<Uri>` bridging `tokio-rustls` into tonic's `Channel`, is tested against a
  real TLS handshake with an in-process tonic server, but with fixed credentials in place of
  a SPIRE agent's `X509Source`. The Go client's own test suite has no test for its
  `DialWorkload` either, only for `DialAdmin`'s pure functions.
- **No "closer" handle, unlike Go's `DialWorkload`.** Go's version returns
  `(conn, closer, err)` so the caller can explicitly close the `X509Source` (stop its
  background SVID-rotation goroutine) alongside the connection. `spiffe-rustls`'s
  `mtls_client(source: X509Source)` builder takes ownership of the `X509Source` by value
  to back the returned `rustls::ClientConfig`'s live rotation, with no way to hand back a
  shared handle for later shutdown. In practice this just means the background
  SVID-refresh task lives for the life of the process (or until the `Channel` and all its
  clones are dropped) rather than being closable on demand — documented on
  `dial_workload` itself.

If this ever becomes a real problem (e.g. a test harness that dials workload connections
in a loop and needs to bound the number of live `X509Source` background tasks), the fix is
either an upstream API change in `spiffe-rustls` or dropping down to the plain `spiffe`
crate and hand-rolling the `rustls::ClientConfig` (verifier + client-cert resolver)
ourselves, keeping our own `X509Source` handle. Given the restart-coordination primitives
below don't depend on `dial_workload` at all (they take a `Channel` from *any* source), this
wasn't worth the extra complexity for a first implementation.

### Coordinated restarts (no process host, no environment injection)

`watch_bundle`/`acquire_lock`/`wait_for_restart` let a service pull its own configuration
directly and in-memory, and safely coordinate a fleet-wide serialized restart when it
changes — without [kickr](https://github.com/bytepunx/kickr) (a process-host base image
that injects the bundle into a child process's environment) and without ever writing
secrets to the OS environment, where they'd be readable via `/proc/<pid>/environ` by
anything sharing the pod's PID namespace. This mirrors the Go client's `WatchBundle`/
`AcquireLock`/`WaitForRestart` design exactly — see `../go/README.md`'s "Coordinated
restarts" section for the full rationale, which applies unchanged here.

This library deliberately does **not**:
- spawn or supervise a child process — it's embedded directly in the process that's
  configuring itself from the bundle;
- write the bundle to environment variables, files, or anywhere outside memory;
- refetch the bundle after the lock is acquired — since there's no replacement process to
  hand it to, the *next* process instance (started fresh by Kubernetes after this one
  exits) fetches it during its own normal startup;
- call `std::process::exit` (or any equivalent) anywhere — the caller decides when to
  actually terminate the process, after its own graceful shutdown.

```rust
use std::time::Duration;
use signet_client::{wait_for_restart_from, signet::v1::GetServiceBundleRequest};
use tokio_util::sync::CancellationToken;

// Fetch once at startup, configure the app in memory.
let bundle = client.get_service_bundle(GetServiceBundleRequest {
    namespace: "default".into(), service: "example".into(),
}).await?.into_inner();

// ... serve traffic ...

// Block until signet reports a change AND this replica holds the restart
// lock (at most one replica restarts at a time, fleet-wide). Handing over the
// bundle's revision makes a change made after the fetch count too.
let lock = wait_for_restart_from(
    client, "default", "example",
    bundle.revision,
    Duration::from_secs(30), // lock TTL — must cover your graceful shutdown
    Duration::from_secs(10), // debounce — absorb rapid successive changes
    CancellationToken::new(),
).await?;

// Do your own graceful shutdown: drain in-flight requests, close resources.

lock.release().await?; // release the lock for the next waiting replica
std::process::exit(0);  // Kubernetes restarts the pod; the new process fetches fresh config
```

`Lock::lost()` reports if the lock is lost unexpectedly (stream error, missed heartbeats)
before you call `release()` — treat that as "another replica may now restart concurrently."

`acquire_lock` queues its first request before it awaits the `AcquireRestartLock` call,
because signet sends nothing, response headers included, until it has read that request.
A request signet refuses (for example with `PERMISSION_DENIED`) returns
`RestartError::OpenStream`.

A change made while the watch was closed, as when signet ends it at the SVID's expiry, is
signalled when the watch reopens: signet sends the bundle's revision as each watch opens and
with each change, and `watch_bundle` compares it with the last one it saw. The first open
signals nothing. One watch remembers the revision for as long as it runs, so a change made
before it first opened is not signalled unless you hand it the revision of your fetch.
`GetServiceBundleResponse.revision` is that revision: pass it to
`watch_bundle_from(client, namespace, service, revision, cancel)` or
`wait_for_restart_from(client, namespace, service, revision, ttl, debounce, cancel)`, and the
watch treats it as the last one it saw, so its first open signals a change made after your
fetch. `watch_bundle` and `wait_for_restart` are those calls with an empty revision, which
signals nothing on the first open, so a change made between the fetch and the first open is
not seen. A signet that predates the revision returns none; the watch then behaves as
`watch_bundle` does and reports only changes made while it is open.

Cancelling the token given to `watch_bundle` stops the watch and closes the receiver, also
before signet has answered the call: a signet that predates the revision sends nothing on
`WatchServiceBundle`, response headers included, until the first change. A
`wait_for_restart` still waiting for a change then returns `RestartError::WatchStopped`.

Cancelling the token ends `wait_for_restart` after that change too. During the debounce it
returns `RestartError::Cancelled` or `RestartError::WatchStopped`. While it is queued for the
lock it returns `RestartError::Cancelled` and ends the lock stream, so signet drops the queued
request, or releases a lock it had just granted. Once `wait_for_restart` has returned a `Lock`,
cancelling does nothing to it: call `release()`.

`wait_for_restart` and `wait_for_restart_from` stop the watch they start when they return, with
the lock or with an error, and when their future is dropped. Your token is not cancelled by
that. A watch you start with `watch_bundle` or `watch_bundle_from` runs until you cancel its
token.

Heartbeats are sent at `ttl / 4`, not `ttl / 2` — this was a real bug found (and already
fixed) in [kickr](https://github.com/bytepunx/kickr)'s own restart-lock client, and is
called out explicitly in
[signet's restart-lock docs](https://github.com/bytepunx/signet/blob/main/docs/restart-lock.md):
"4 consecutive missed heartbeats exhaust the TTL." A single background task owns the
`AcquireRestartLock` stream for the entire hold duration — reading `TTL_EXTENDED` acks to
keep the tracked expiry current *and* so a stream error or close while holding is
detectable as lock loss, distinguishable from an intentional `release()` — mirroring the
Go client's "a single goroutine/task must continuously read the stream" requirement.

#### A note on `release()`'s idempotence, and other API design choices

`Lock::release()` takes `&self` and is runtime-idempotent (safe to call more than once),
matching Go's design, rather than taking `self` to make double-release a compile error.
See the doc comment on `Lock` in `src/restart.rs` for the full rationale — in short, a
`Lock` is a live network resource coordinated by a background task, not a value naturally
consumed at one call site, and idempotence is more useful than a compile-time guarantee
that would force an `Option<Lock>`/`.take()` dance at every call site.

`acquire_lock` doesn't take a cancellation token the way Go's does (Go needs one because a
goroutine blocks in a synchronous `Recv()` that only a context can interrupt); in Rust, the
"waiting to be acquired" phase runs directly in the caller's own `async fn`, so wrapping the
call in `tokio::time::timeout(...)` (or racing it in a `select!`) cancels it for free. See
the module doc comment at the top of `src/restart.rs` for more on where this crate's design
deliberately diverges from a literal Go-to-Rust port, and why.

## Testing

```text
cargo test
```

`scripts/test-client-rust.sh`, from the repository root, runs the tests in Docker, as CI and
the release workflow do. It keeps the build output in a Docker volume, so the checkout stays
writable for the `cargo publish` that follows it in a release.

No test needs a signet instance or any network beyond loopback. Most run against
hand-written fakes (implementing the same internal `LockStream`/`WatchStream` traits the
real `tonic`-backed streams implement), mirroring the fake-based pattern in
`../go/restart_test.go`. A fake stream has no response headers to wait for, so
`acquire_lock` and `watch_bundle` are also run against an in-process gRPC server that, like
signet, answers nothing until it has read the first lock request and, like an older signet,
nothing to a watch until the first bundle change. The tests cover:

- the workload connector's expiry, in `src/expiry.rs` and the tests of `dial_workload`'s
  connector: with a real mTLS handshake to a tonic health server whose certificate expires
  within seconds, a held `Watch` fails before the expiry and nothing is delivered after, and
  the same channel then reaches a server presenting a new certificate; the same for an SVID
  that expires, after which a call is refused with `UNAVAILABLE`, as it is for an SVID or a
  server certificate that has expired already.
- `acquire_lock` rejects `ttl <= 0` with a specific `RestartError::InvalidTtl`, before ever
  opening a stream (and `validate_ttl`'s whole-second truncation/flooring is tested
  directly).
- `acquire_lock` against that server: `ACQUIRED` at once, and `QUEUE_POSITION` then
  `ACQUIRED`, each with exactly one initial request and no deadlock; a refused first
  request returns `RestartError::OpenStream`.
- `QUEUE_POSITION` → `QUEUE_POSITION` → `ACQUIRED` handoff, with nothing sent while
  waiting.
- A stream error, and a clean stream close, before `ACQUIRED` both surface as a clear
  `Result::Err` (never a hang or panic) — verified with an explicit `tokio::time::timeout`
  guard.
- Heartbeat interval is `ttl_secs / 4`.
- `TTL_EXTENDED` updates the tracked expiry.
- Lock loss (stream error/close while held) is reported via `Lock::lost()`, and is *not*
  reported after an intentional `release()` — including the "value observed after release
  is deterministically `None`" case, not just "a timeout elapsed" (see the comment on
  `release_does_not_report_lost` in `src/restart.rs` for a real race this test used to have
  and no longer does).
- `release()` is idempotent.
- `watch_bundle`'s reconnect loop coalesces rapid successive changes into a single pending
  signal (bounded `mpsc` channel of capacity 1, filled via non-blocking `try_send`).
- `watch_bundle` reconnects with backoff (1s doubling to a 30s cap) after a stream error and
  eventually delivers a change.
- A watch started from a revision signals once when its first `CURRENT` carries another one,
  and not when it carries the same one, none, or when the watch started from an empty
  revision, as `watch_bundle` does.
- Across reconnects, another revision on reopening is one signal. The first revision, an
  unchanged one, and one a change already carried are none. A received revision returns the
  backoff to its minimum.
- Cancelling while that server has not answered the watch call closes `watch_bundle`'s
  receiver, and makes `wait_for_restart` return `RestartError::WatchStopped`.
- Against a server that reports one change and then only queues the lock request,
  cancelling makes `wait_for_restart` return `RestartError::Cancelled` and ends the lock
  stream; cancelled after the change but before the lock wait, it sends no lock request.
- That server sees `wait_for_restart`'s watch closed, with the token never cancelled, once the
  call returns the lock, once it returns `RestartError::ClosedBeforeAcquired`, and when its
  future is dropped while queued for the lock.
- `dial_admin`/`admin_transport_decision`: empty/whitespace-only token rejected; loopback
  address defaults to plaintext; non-loopback address requires TLS; `force_tls` upgrades a
  loopback address; a CA PEM bundle forces TLS even on loopback; an invalid CA PEM bundle
  produces a specific `ClientError::InvalidCaPem`/`CaPemParse`, not a generic error;
  `plaintext` overrides a non-loopback address back to plaintext and is a no-op on an
  already-plaintext loopback address; `force_tls`+`plaintext` and `plaintext`+non-empty
  `ca_pem` each produce their own specific conflict error (an empty `ca_pem` slice doesn't
  trip the latter).

Two tests go beyond the Go suite, surfaced by porting the design into Rust's ownership
model: `lost_is_none_immediately_after_acquire` (a caller polling `Lock::lost()` rather than
awaiting it should see a clean `None`, not block) and
`acquire_lock_stream_closed_before_acquired_is_a_clear_error` (Rust's `Option<T>`-returning
`recv()` makes "stream ended cleanly" a distinct case from "stream errored," both of which
must fail acquisition clearly).

To also build/test the `spiffe-workload` feature (pulls in `spiffe`/`spiffe-rustls`/
`rustls`/`tokio-rustls`):

```text
cargo test --features spiffe-workload
cargo build --examples --features spiffe-workload
```

That feature's tests additionally cover `dial_workload`'s "no identity issued" retry
(`retry_until_identity_issued` in `src/client.rs`) against a fake probe closure, with no
real SPIRE agent required: a first-attempt success never retries; repeated "no identity
issued" failures back off 1s then 2s before a later success (no further delay once it
succeeds); any other Workload API error (e.g. a genuine `PermissionDenied` unrelated to
missing identity) returns immediately, unretried; and exhausting all 5 attempts backs off
the full 1s/2s/4s/8s schedule and returns `ClientError::WorkloadNoIdentityIssued` naming
the attempt count and the last underlying error. These run under
`#[tokio::test(start_paused = true)]`, so Tokio's virtual clock auto-advances through the
backoff sleeps instantly rather than the tests actually taking up to 15s wall-clock time.
