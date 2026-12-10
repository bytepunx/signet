# signet (Go client)

Go client library for [signet](https://github.com/bytepunx/signet), generated from
the schema in the mono-repo's [`proto/`](../proto), which `buf generate` reads as a directory (see `buf.gen.yaml`).

```text
go get github.com/bytepunx/signet/client-go@vX.Y.Z
```

The module path is `github.com/bytepunx/signet/client-go`. It changed from
`github.com/bytepunx/signet-clients/go` when the client moved into the mono-repo; that
breaks importers of the old path, which must update their imports to the new one.

## Releasing

Go modules need no separate publish step. The operator runs `flai release --pending`, which
pushes the tag `client-go/vX.Y.Z`, the tag form Go requires for a module in a subdirectory
of its repository, so the tag alone makes that version resolvable via `go get`.
[`release-client-go.yml`](../.github/workflows/release-client-go.yml) runs on that tag:
it regenerates the stubs and tests, asks `proxy.golang.org` to index the version so it
appears on [pkg.go.dev](https://pkg.go.dev/github.com/bytepunx/signet/client-go)
immediately rather than on first request, and creates the GitHub Release named by the tag,
which is this client's changelog. The operator's steps are in
[docs/operators/release.md](../docs/operators/release.md).

## Usage

### Workload access (SecretsService, SPIFFE mTLS)

```go
conn, closer, err := signet.DialWorkload(ctx, "signet.internal:8443",
    "unix:///run/spire/sockets/agent.sock", "example.org")
if err != nil {
    log.Fatal(err)
}
defer conn.Close()
defer closer()

client := signet.SecretsClient(conn)
resp, err := client.GetSecret(ctx, &signetv1.GetSecretRequest{
    Namespace: "default",
    Service:   "example",
    Name:      "api-key",
})
```

`DialWorkload` retries automatically, no opt-in required, if it loses the race between a
freshly-created pod's SPIFFE identity registration and this call: SPIRE's
controller-manager registers a new pod's identity reactively (off the pod's own creation
event), and that registration takes a few seconds to propagate to the node-local SPIRE
agent this dials. A Job's very first `DialWorkload` call is the sharpest case, since it
has no prior pod that might already have won this race for the same ServiceAccount. On
"no identity issued" (and only that failure — anything else is returned immediately), it
retries up to 5 times total (the initial attempt plus 4 retries), backing off 1s, 2s, 4s,
8s between them (~15s worst case) — the exact schedule verified working in a real
downstream consumer that hit this race. See
[bytepunx/signet-clients#33](https://github.com/bytepunx/signet-clients/issues/33).

Each connection `DialWorkload` makes ends one second before either certificate expires: the
SVID the client presented, or the first certificate of the server's chain to expire, the trust
anchor included. A call or stream still on the connection then fails with `UNAVAILABLE`, and
nothing is delivered or sent after the expiry. No handshake is made with an SVID that is within
that second of expiring, and none succeeds against an expired server certificate; calls made
then fail with `UNAVAILABLE` too. The channel you hold reconnects on its own for the next
call, with the SVID and the server's certificate current then, so keep one channel and let it
do so. A call made before the expiry may still have been carried out when its answer is cut.

### Operator access (AdminService/GitOpsService, bearer token)

```go
conn, err := signet.DialAdmin("localhost:8444", token, nil, false, false)
if err != nil {
    log.Fatal(err)
}
defer conn.Close()

admin := signet.AdminClient(conn)
status, err := admin.Status(ctx, &adminv1.StatusRequest{})
```

`DialAdmin` picks transport security from `addr`: loopback addresses (the documented
`kubectl port-forward` workflow) default to plaintext, everything else upgrades to TLS
automatically. The last two parameters override that heuristic in opposite directions —
`forceTLS` requests TLS even for a loopback address, and `plaintext` forces insecure
transport even for a non-loopback address, bypassing the heuristic entirely. `plaintext`
exists for dialing a real in-cluster admin listener by its cluster-DNS name (a
non-loopback address) once signet exposes one
([bytepunx/signet#19](https://github.com/bytepunx/signet/issues/19)): that listener is
intentionally still plaintext-behind-bearer-token, not TLS-terminated, and without
`plaintext` the loopback heuristic would pick TLS and the handshake would fail
immediately. Per-RPC bearer-token authentication is unaffected either way. `forceTLS` and
`plaintext` are mutually exclusive with each other, and `plaintext` is mutually exclusive
with a non-empty `caPEM`; `DialAdmin` returns an error if either combination is
requested. See
[bytepunx/signet-clients#32](https://github.com/bytepunx/signet-clients/issues/32).

See `examples/getsecret` for a complete runnable example.

### Coordinated restarts (no process host, no environment injection)

`WatchBundle`/`AcquireLock`/`WaitForRestart` let a service pull its own configuration
directly and in-memory, and safely coordinate a fleet-wide serialized restart when it
changes — without [kickr](https://github.com/bytepunx/kickr) (a process-host base image
that injects the bundle into a child process's environment) and without ever writing
secrets to the OS environment, where they'd be readable via `/proc/<pid>/environ` by
anything sharing the pod's PID namespace.

This library deliberately does **not**:
- spawn or supervise a child process — it's embedded directly in the process that's
  configuring itself from the bundle;
- write the bundle to environment variables, files, or anywhere outside memory;
- refetch the bundle after the lock is acquired — since there's no replacement process to
  hand it to, the *next* process instance (started fresh by Kubernetes after this one
  exits) fetches it during its own normal startup.

```go
client := signet.SecretsClient(conn)

// Fetch once at startup, configure the app in memory.
bundle, err := client.GetServiceBundle(ctx, &signetv1.GetServiceBundleRequest{
    Namespace: "default", Service: "example",
})

// ... serve traffic ...

// Block until signet reports a change AND this replica holds the restart
// lock (at most one replica restarts at a time, fleet-wide).
lock, err := signet.WaitForRestart(ctx, client, "default", "example",
    30*time.Second /* lock TTL — must cover your graceful shutdown */,
    10*time.Second /* debounce — absorb rapid successive changes */,
    signet.WithRevision(bundle.GetRevision()) /* the revision of your fetch */)
if err != nil {
    log.Fatal(err)
}

// Do your own graceful shutdown: drain in-flight requests, close resources.

lock.Release() // release the lock for the next waiting replica
os.Exit(0)      // Kubernetes restarts the pod; the new process fetches fresh config
```

The watch reconnects on its own when its stream breaks, as it does at each SVID expiry.
signet sends a revision of the bundle when a watch opens and with each change, so a change
made while the watch was closed is signalled when it reopens.

`WaitForRestart` stops its watch when it returns, with the lock or an error. A watch you start
with `WatchBundle` runs until its context is done.

A watch that was never open has no revision to compare. To report a change made between your
`GetServiceBundle` and the first open of the watch, hand it the revision of your fetch:
`signet.WithRevision(bundle.GetRevision())`, the last argument of `WatchBundle` and
`WaitForRestart`. The watch then signals when its first open shows a different revision. Without
the option the first open signals nothing, so that change goes unreported.

An older signetd sends no revision, in `GetServiceBundle` or on the watch. `WithRevision("")`
then has no effect, a change made after your fetch is never signalled, and neither is one made
while the watch was closed.

`Release` half-closes the lock stream and waits up to 1s for the server to end it. A server
that does not end the stream (older signetd) has the call cancelled after that grace, which
frees the lock server-side, so `Release` always returns within about a second and reports no
error for the cancellation. `Release` is idempotent.

`Lock.Lost()` reports if the lock is lost unexpectedly (stream error, missed heartbeats)
before you call `Release` — treat that as "another replica may now restart concurrently."

See `examples/restart-on-change` for a complete runnable example, and
[signet's restart-lock docs](https://github.com/bytepunx/signet/blob/main/docs/restart-lock.md)
for the underlying protocol.

See also `examples/echo`, a container-oriented, env-var-configured smoke-test fixture (used by
the [signet-smoke-test](https://github.com/bytepunx/signet-smoke-test) harness) that combines
both of the above — it is **test-only** and deliberately prints secrets to stdout.

## Regenerating stubs

```text
buf generate
```

Reads `signet/v1` and `admin/v1` from `../proto/proto` and regenerates `gen/`. A schema change
and the code that uses it go in one pull request.
