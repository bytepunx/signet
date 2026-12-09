# signet-client (Python)

Python client for [signet](https://github.com/bytepunx/signet), generated from
the schema in the mono-repo's [`proto/`](../proto), which `buf generate` reads as a directory (see `buf.gen.yaml`).

Mirrors the [Go client](../client-go)'s design: synchronous `grpc` (not `grpc.aio`), with a
background daemon thread doing the blocking read loop for each of the restart-lock
stream and the bundle-watch stream — the same one-goroutine-per-stream shape as the Go
client, translated to Python's concurrency idioms (`threading.Event` instead of
`context.Context`, exceptions instead of `(value, error)` tuples, a context-manager
`Lock`/`Watch` instead of an explicit `Release`/close call only).

## Install

```text
pip install signet-client
```

Workload access (`dial_workload`, SPIFFE mTLS) requires an optional extra — see
[SPIFFE support](#spiffe-support) below:

```text
pip install signet-client[workload]
```

### Releases

A release is the tag `client-python/vX.Y.Z`, created by `flai release --pending`. The
version is the tag with `client-python/v` removed, written into `pyproject.toml` at build
time by `scripts/set-client-python-version.sh`. The checked-in `version` is a placeholder
and no commit bumps it.

[`release-client-python.yml`](../.github/workflows/release-client-python.yml) runs on that
tag only. It runs the tests, builds the sdist and wheel, publishes to
[PyPI](https://pypi.org/project/signet-client/), and creates the GitHub Release
`client-python/vX.Y.Z` with the tag annotation and the commits since the previous tag as
its notes. `CHANGELOG.md` is not maintained any more; the releases are the changelog.

Publishing uses [Trusted Publishing](https://docs.pypi.org/trusted-publishers/) (OIDC, no
stored token). The publisher registered on pypi.org for `signet-client` names repository
`bytepunx/signet`, workflow `release-client-python.yml`, and no environment;
[`docs/operators/release.md`](../docs/operators/release.md) has the steps.

## Regenerating stubs

```text
buf generate
```

Requires the `buf` CLI. Reads `signet/v1` and `admin/v1` from `../proto/proto` and regenerates `src/signet/v1` and `src/admin/v1`
(messages, type stubs, and gRPC service stubs) as PEP 420 namespace packages — no
`__init__.py` needed. Generated output is gitignored; both local development and CI run
`buf generate` before building or testing.

## Usage

### Operator access (AdminService/GitOpsService, bearer token)

```python
from signet_client import dial_admin, admin_client
from admin.v1 import admin_pb2 as pb

channel = dial_admin("localhost:8444", token)
try:
    admin = admin_client(channel)
    status = admin.Status(pb.StatusRequest())
finally:
    channel.close()
```

Loopback addresses (`localhost`, `127.0.0.1`, `::1`) default to plaintext (the
documented `kubectl port-forward` workflow); every other address is upgraded to TLS
automatically, using the system trust store unless a CA bundle is passed. Pass
`force_tls=True` to require TLS even for a loopback address, or `ca_pem=read_ca_file(path)`
to pin a specific CA.

Pass `plaintext=True` to force insecure transport credentials even for a **non-loopback**
address, bypassing the loopback heuristic entirely — this is what you need once signet
exposes a real in-cluster admin listener ([bytepunx/signet#19](https://github.com/bytepunx/signet/issues/19)):
dialing that Service by its cluster-DNS name is a non-loopback address, but the listener
is intentionally still plaintext-behind-bearer-token, not TLS-terminated. Without
`plaintext=True`, the loopback heuristic picks TLS and the handshake fails immediately
("wrong version number") against a server that never speaks TLS on that listener. Per-RPC
bearer-token authentication is unaffected either way. `plaintext` is mutually exclusive
with `force_tls` and with a non-empty `ca_pem` — `dial_admin` raises `ValueError` for
either combination. See issue #32 of the retired clients repository.

This fix applies to `dial_admin` only. `dial_workload` (SPIFFE mTLS) is unaffected by it;
see [SPIFFE support](#spiffe-support) below.

Implementation note: the bearer token is injected via a `grpc` client interceptor
rather than `grpc.CallCredentials`. grpc-python's call-credentials machinery refuses to
attach to a plaintext channel (there's no public equivalent of Go's
`PerRPCCredentials.RequireTransportSecurity() == false` escape hatch that lets the Go
client send tokens over the documented plaintext loopback path), so an interceptor —
which works uniformly for both the plaintext and TLS cases — was the more portable
choice here.

### Workload access (SecretsService, SPIFFE mTLS)

```python
from signet_client import dial_workload, secrets_client
from signet.v1 import secrets_pb2 as pb

channel, source = dial_workload("signet.internal:8443",
    "unix:///run/spire/sockets/agent.sock", "example.org")
try:
    client = secrets_client(channel)
    resp = client.GetSecret(pb.GetSecretRequest(
        namespace="default", service="example", name="api-key"))
finally:
    channel.close()
    source.close()  # releases the X509Source's background Workload API connection
```

See `examples/getsecret` for a complete runnable example.

Dial once. The channel follows the SVID as SPIRE rotates it, and holds one connection per
SVID ([ADR-0007](../design/adrs/0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md)):

- A new SVID takes the next call, also on a stub you made earlier. A rotation cuts no call,
  stream, or restart lock.
- One second before an SVID expires, its connection closes. Calls and streams still open on
  it end with `CANCELLED`. A call cut off this way may or may not have been carried out.
  - A watch from `watch_bundle` reopens by itself on the current SVID.
  - A held restart lock sets `lost_event`. Take it again if you still need it.
  - A replica still waiting in `acquire_lock` gets `SignetError`, and must ask again.
- With no unexpired SVID, a call raises a `grpc.RpcError` with `UNAVAILABLE`, and
  `dial_workload` raises `SignetError`.
- If the source stops after a Workload API error, calls fail with `UNAVAILABLE`. Close the
  channel and the source, and dial again.
- One second before the first certificate of the server's chain expires, trust anchor
  included ([ADR-0009](../design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md)),
  the connection closes. Calls and streams still open on it end with `UNAVAILABLE`, while a
  cut at the SVID's expiry still gives `CANCELLED`. A later call connects again with the
  server's current certificate, and fails with `UNAVAILABLE` if that has expired.

### SPIFFE support

SVID/trust-bundle fetching uses [`spiffe`](https://pypi.org/project/spiffe/) (source:
[HewlettPackard/py-spiffe](https://github.com/HewlettPackard/py-spiffe)) — the
actively-maintained Python SPIFFE Workload API client. This was verified, not assumed,
while building this module: the package everyone calls "pyspiffe" in conversation is
actually published on PyPI as `spiffe` (`pyspiffe` itself is unclaimed/404), release
history runs through v0.3.0, and the GitHub repo had commits within the week this
client was built. It's a companion, not a fork, of `go-spiffe` — same SPIFFE org
ecosystem, HPE-maintained.

signet's workload listener presents an X.509 certificate with **only a SPIFFE URI SAN**,
which is normal for a SPIFFE X.509-SVID. `grpc-python`'s hostname check examines DNS and IP
SANs only, so it refuses such a certificate with `Hostname Verification Check failed`,
`grpc.ssl_target_name_override` changes nothing, and it offers no hook to check a SPIFFE ID
in its place. So `dial_workload` makes the TLS connection itself, in a bridge in your
process, and `grpc-python` talks to the bridge in plaintext
([ADR-0010](../design/adrs/0010-the-python-workload-client-makes-its-tls-connection-to-signet-in-a-bridge-that.md)).
ADR-0007's rules for rotation and expiry above still hold.

- The bridge presents the SVID and trusts the trust bundle of `trust_domain`. In place of
  the hostname check it requires that the server's certificate has exactly one URI SAN, a
  SPIFFE ID that is a member of `trust_domain`, as the Go client's `AuthorizeMemberOf`
  does. signet's certificate needs no DNS name, and nothing changes in signet or SPIRE.
- A server that fails this, or that cannot be reached, fails the call with `UNAVAILABLE`.
  `__call__` and `with_call` give the reason in the error's details. Every refusal is also
  logged as a warning by the `signet_client._tls_bridge` logger.
- The bridge costs one more copy of each byte inside the process, a unix socket in a
  temporary directory of mode 0700 that holds nothing else, and a thread for each open
  connection. Closing the channel removes them.
- It needs a platform with unix sockets, as the Workload API's own socket does.

`dial_admin` (bearer-token access) does not use SPIFFE mTLS and is unaffected.

### Coordinated restarts (no process host, no environment injection)

`watch_bundle`/`acquire_lock`/`wait_for_restart` let a service pull its own
configuration directly and in-memory, and safely coordinate a fleet-wide serialized
restart when it changes — without [kickr](https://github.com/bytepunx/kickr) (a
process-host base image that injects the bundle into a child process's environment)
and without ever writing secrets to the OS environment, where they'd be readable via
`/proc/<pid>/environ` by anything sharing the pod's PID namespace.

This library deliberately does **not**:
- spawn or supervise a child process — it's embedded directly in the process that's
  configuring itself from the bundle;
- write the bundle to environment variables, files, or anywhere outside memory;
- refetch the bundle after the lock is acquired — since there's no replacement process
  to hand it to, the *next* process instance (started fresh by Kubernetes after this
  one exits) fetches it during its own normal startup;
- call `sys.exit()` / `os._exit()` — the caller decides when to actually terminate.

```python
from signet_client import secrets_client, wait_for_restart
from signet.v1 import secrets_pb2 as pb

client = secrets_client(channel)

# Fetch once at startup, configure the app in memory.
bundle = client.GetServiceBundle(pb.GetServiceBundleRequest(
    namespace="default", service="example"))

# ... serve traffic ...

# Block until signet reports a change AND this replica holds the restart
# lock (at most one replica restarts at a time, fleet-wide).
lock = wait_for_restart(client, "default", "example",
    ttl_seconds=30,       # must cover your graceful shutdown
    debounce_seconds=10,  # absorb rapid successive changes
    revision=bundle.revision)  # the fetch's revision, so a change since it is reported

# Do your own graceful shutdown: drain in-flight requests, close resources.

lock.release()  # release the lock for the next waiting replica
sys.exit(0)      # Kubernetes restarts the pod; the new process fetches fresh config
```

A change made while the watch stream was closed, as while it reconnects, is reported
when the stream reopens: signet sends the bundle's revision then, and the watch compares
it with the last one it saw. A change made between your `GetServiceBundle` and the first
open of the watch is reported the same way if you hand the fetch's revision over: pass
`bundle.revision` as the `revision` argument of `watch_bundle` or `wait_for_restart`, and
the watch's first open signals a change when its revision differs. Without it the watch
has nothing to compare on its first open, and such a change is not reported. The
comparison belongs to one `Watch`: a watch you start again, as on a new channel, has only
the revision you give it. An older signetd returns no revision, in `GetServiceBundle` or
on the watch, so `bundle.revision` is empty and a change made in between is not reported.

`Lock.lost_event` (a `threading.Event`) is set, at most once, if the lock is lost
unexpectedly (stream error, or the server closing the stream) before you call
`release()` — `Lock.lost_error` then holds the triggering exception. Treat this as
"another replica may now restart concurrently."

`release()` half-closes the lock stream and waits up to 1s for the server to end it, then
cancels the call, so it returns even against an older signetd that never ends the stream
on a half-close. The cancel is not reported as a lost lock.

Heartbeats are sent automatically at **`ttl_seconds / 4`** — signet's documented
convention ("4 consecutive missed heartbeats exhaust the TTL"; see
[signet's restart-lock docs](https://github.com/bytepunx/signet/blob/main/docs/restart-lock.md)).
`ttl_seconds / 2` is a real bug that was previously found and fixed in
[kickr](https://github.com/bytepunx/kickr), signet's existing process-host client — the
`/4` interval is deliberate here, not a typo.

A single background thread owns the lock stream's `recv()` for its entire held
duration — not just fire-and-forget heartbeat sends — so `TTL_EXTENDED` acks update
`Lock.expires_at`, and a stream error or server-initiated close while holding the lock
is detected promptly as lock loss, distinguishable from an intentional `release()`.

See `examples/restart_on_change` for a complete runnable example. See also `examples/echo`, a TEST-ONLY, env-var-configured container fixture for verifying this client against a live signet + SPIRE cluster — currently **not** deployed by the [signet-smoke-test](https://github.com/bytepunx/signet-smoke-test) harness, since the SPIFFE workload mTLS gap above means it can't connect anyway; see that repo's README for the corresponding TODO.

## Testing

```text
buf generate
pip install -e ".[dev,workload]"
pytest
```

(`[workload]` is only needed for `tests/test_workload.py` and
`tests/test_workload_expiry.py`; the rest of the suite has no dependency on it.)

The tests are synchronous. Most are driven against hand-written fakes, such as those of the
narrow `LockStream`/`WatchStream` protocols the state machines depend on (see
`tests/fakes.py`). None needs a signet or SPIRE instance;
`tests/test_workload_expiry.py` makes real TLS handshakes over loopback. Coverage includes:

- `acquire_lock` rejects `ttl_seconds <= 0` with a clear message, before any stream is
  opened.
- `QUEUE_POSITION` → `ACQUIRED` handoff.
- A stream error before `ACQUIRED` surfaces as a clear `SignetError` (not a hang, not a
  bare exception).
- Heartbeat interval is `ttl_seconds / 4`.
- `TTL_EXTENDED` updates `Lock.expires_at`.
- Lock loss (stream error/close while held) sets `Lock.lost_event` /
  `Lock.lost_error`, distinguishable from an intentional `release()`.
- `release()` is idempotent; the recv/heartbeat threads actually terminate afterwards
  (checked directly, not just inferred).
- `release()` returns against a stream the server never ends (the call is cancelled after
  the grace, `lost_event` stays unset), and returns promptly without cancelling when the
  stream ends.
- `watch_bundle` coalesces rapid successive changes into one pending signal.
- `watch_bundle` reconnects with backoff after a stream error and eventually delivers a
  change; backoff is verified to actually elapse between retries.
- `watch_bundle` reports a change made while its stream was closed, and nothing for its
  first stream or for a reopen on an unchanged bundle.
- `watch_bundle` given a revision signals when its first stream's bundle differs from it,
  and nothing when it is the same or none is given; `wait_for_restart` passes it on.
- `wait_for_restart`'s debounce coalescing, that it never calls anything resembling
  `GetServiceBundle`, and that it always closes its watch — including when
  `acquire_lock` raises.
- `dial_admin`: empty/whitespace-only token rejected; loopback address defaults to
  plaintext; non-loopback address requires TLS; `force_tls` upgrades a loopback
  address; `plaintext` forces insecure transport credentials for a non-loopback
  address; `plaintext` is mutually exclusive with `force_tls` and with a non-empty
  `ca_pem`; invalid CA PEM produces a clear parse-error message (both "no certificates
  found" and "certificate block fails to parse" cases), not a generic `grpc`/OpenSSL
  exception; a valid self-signed CA is accepted.
- The `_GrpcLockStream`/`_GrpcWatchStream` adapters that bridge grpc-python's
  request-iterator-based bidi-streaming API to the imperative `send`/`recv`/`close_send`
  protocol above — the one piece of genuinely novel concurrency logic in this port that
  isn't a direct translation of anything in the Go client (Go's generated stub already
  exposes an imperative stream).
- `dial_workload`: a clear, actionable error when the optional `spiffe` extra isn't
  installed; invalid trust domain; Workload API connection failure; no bundle available
  for the requested trust domain (and that the X509Source is still closed on that
  failure path); an expired SVID; a full successful dial against a fake SPIFFE source
  built from a real self-signed certificate.
- Rotation and expiry (`tests/test_rotation.py` with fakes,
  `tests/test_workload_expiry.py` with real handshakes): a stub made before a rotation
  answers after the first SVID has expired; a rotation cuts no call; calls, streams, and a
  restart lock on the expiring connection end; a watch reopens on the new SVID; no call is
  made, and no handshake, with an expired certificate.

## Known deviations from the Go client

- **Admin bearer-token transport**: implemented via a `grpc` client interceptor instead
  of `grpc.CallCredentials`, for the reason described above — functionally equivalent
  (the token is injected into every RPC's metadata either way), just a different
  mechanism.
- **No context/deadline threading**: Go's client takes a `context.Context` everywhere,
  so a caller can cancel `AcquireLock`/`WatchBundle`/`WaitForRestart` from outside. This
  client instead exposes `timeout` parameters on the blocking calls that want them
  (`Watch.wait_for_change(timeout=...)`) and a `close()`/`release()` you call yourself;
  there is no built-in "cancel this in-flight acquire from another thread" primitive
  beyond that. This was a deliberate scope cut to keep the surface area idiomatic
  rather than a `context.Context` reimplementation; revisit if a real caller needs it.
