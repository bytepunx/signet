---
title: grpc and gun (Elixir gRPC client)
updated: 2026-12-09
status: active
topics: [client-elixir, grpc]
---

# grpc and gun

| | |
|---|---|
| Version | `grpc` 1.0.5 (with `grpc_core` 1.0.5), `gun` 2.4.1, `cowlib` 2.21.0 |
| Used in | `client-elixir/`: every connection to signet and to the SPIRE Workload API |
| Pinned in | `client-elixir/mix.exs` and `mix.lock` |

## Why

`grpc` (elixir-grpc) is the only maintained gRPC implementation for Elixir. Its 1.0
release split the package into a client (`grpc`) and a server (`grpc_server`); the client
is all this library needs. It takes a `GRPC.Credential` whose `ssl` keyword passes
straight through to Erlang `ssl`, which is what lets `Signet.Workload` hand it an
in-memory certificate chain, a PKCS#8 key, a trust bundle, and a `verify_fun`. Its
resolver accepts `unix:///path` targets, which the Workload API dial needs.

`gun` is the HTTP/2 transport `grpc` drives by default and is declared optional there;
it is pinned here because its adapter is the one that opens Unix domain sockets
(`:gun.open_unix/2`). `grpc` constrains it to `~> 2.4.0`.

## What the workload channel relies on

gun reconnects with the TLS options it was opened with, so a new SVID can only arrive on a
new connection. The channel `Signet.Workload.connect/4` returns therefore uses signet's own
client adapter, `Signet.Workload.Connection`, passed with `:adapter`, over one
`GRPC.Client.Adapters.Gun` connection per SVID (`Signet.Workload.Rotation`). It rests on
behaviour `grpc` does not promise. Check each item when `grpc` or `gun` is upgraded; the
tests in `client-elixir/test/signet/workload/connection_test.exs` use real handshakes.

| Relied on | In |
|-----------|----|
| Every call and stream operation goes through `stream.channel.adapter`, so a stream stays on the connection it was opened on | `GRPC.Stub`, `GRPC.Client.Stream` |
| `adapter_payload.conn_pid` must be a live pid, else the call falls back to the channel the caller holds | `GRPC.Stub.call` |
| A connection opened with `ref: nil` is not shared; with a `ref`, a second connect returns the first process | `Gun.ConnectionProcess` |
| The connection process keeps its Gun process as `gun_pid` in its state, read with `:sys.get_state/1` | `Gun.ConnectionProcess` |
| Killing the connection process fails the streams on it; `Gun.disconnect/1` and `:gun.close/1` alone leave them waiting | `Gun.StreamResponseProcess` |
| gun whose owner dies holds the socket for open streams, so `:gun.close/1` is called too | `gun` |
| A lost connection surfaces as `INTERNAL` or `UNKNOWN` with a message starting `:connection_error:` or `:stream_error:`, which the adapter turns into `UNAVAILABLE` | `Gun` adapter |
| With `retry: 0` a failed dial returns at once and a dropped connection ends the Gun process | `gun` |
| A dial runs inside `GRPC.Client.Supervisor`, so one that waits delays every other connect in the VM | `Gun.ConnectionProcess` |
| The client connection process is restarted if it crashes, and calls the adapter's `connect/2` again | `GRPC.Client.Connection` |

The test server speaks HTTP/2 with `cowlib`, already present through `gun`, rather than
adding `grpc_server`: it closes and counts connections directly.

## Known advisory

`mix hex.audit` reports CVE-2026-43966 (GHSA-w4f7-4cxr-rv3c) on `gun` and `cowlib`: HTTP
response splitting when structured header values are built from bytes outside the visible
ASCII range. This client builds every header it sends from fixed ASCII (`authorization:
Bearer` with a trimmed token, `workload.spiffe.io: true`) and never from untrusted input,
so the affected path is not reachable here. No `gun` release inside `grpc`'s constraint
carries a fix as of 2026-10-27; revisit when `grpc` lifts the constraint or `cowlib`
publishes one.

## Alternatives considered

- `grpc`'s Mint adapter: pure Elixir, but its connection process has no Unix-socket
  path, and the Workload API is only reachable over one.
- `grpcbox` (Erlang): server-oriented, with hand-written client dispatch over
  `gpb` messages; no generated typed stubs.
