---
title: grpc and gun (Elixir gRPC client)
updated: 2026-12-09
status: active
topics: [client-elixir, grpc]
---

# grpc and gun

| | |
|---|---|
| Version | `grpc` 1.1.0 (with `grpc_core` 1.1.0), `gun` 2.7.0, `cowlib` 2.23.0 |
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
(`:gun.open_unix/2`). `grpc` 1.1 constrains it to `~> 2.7.0`. `cowlib` comes in through `gun`; `mix.exs` also floors it at 2.22.0, so a later `mix deps.update` cannot resolve below the release that fixed the advisories under Known advisory.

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
| A lost connection surfaces as `UNAVAILABLE` with a message starting `connection_error:`; a stream whose connection went away as `INTERNAL` with a message starting `stream_error:`, which the adapter turns into `UNAVAILABLE` | `Gun` adapter |
| With `retry: 0` a failed dial returns at once and a dropped connection ends the Gun process | `gun` |
| A dial is a single attempt with `retry: 0`: the handshake runs after the connection process starts, and `connect/2` waits for it outside `GRPC.Client.Supervisor`, so a slow host does not delay other connects | `Gun.ConnectionProcess` |
| The client connection process is restarted if it crashes, and calls the adapter's `connect/2` again | `GRPC.Client.Connection` |

The server's certificate is bounded as well (ADR-0009). `Signet.Workload.Rotation` wraps the
`verify_fun` of each dial so that it sends every accepted certificate to the dialer. This
relies on Erlang `ssl` (OTP 28), probed and tested:

| Relied on | In |
|-----------|----|
| `verify_fun` is called on every handshake with each intermediate as `:valid` and the leaf as `:valid_peer`, never the trust anchor, so the anchor is the bundle certificate that issued a presented one (`:public_key.pkix_is_issuer/2`) | `ssl` |
| `:ssl.peercert/1` gives the leaf only and `connection_information/2` no chain, so the `verify_fun` is the only route to the chain | `ssl` |
| `reuse_sessions: false` stops a handshake from being resumed, which would skip the `verify_fun` | `ssl` |
| The `verify_fun`'s messages are in the dialer's mailbox when `Gun.connect/2` returns, since the connection is up only after the handshake | `Gun.ConnectionProcess` |
| An expired certificate is found when the wall clock passes the second after its `notAfter` begins, and fails the handshake with `{:tls_alert, {:certificate_expired, _}}` | `ssl` |
| A trust anchor's expiry is not checked by `ssl` | `ssl` |

The test server speaks HTTP/2 with `cowlib`, already present through `gun`, rather than
adding `grpc_server`: it closes and counts connections directly.

## Known advisory

`mix hex.audit` reports nothing against these versions: "No retired or security advisory
packages found" (2026-12-09). Three advisories applied to the earlier pins (`grpc_core`
1.0.5, `gun` 2.4.1, `cowlib` 2.21.0), and the upgrade to the releases above fixed all three:

| Advisory | In | Fixed in |
|----------|----|----------|
| CVE-2026-43966 (GHSA-w4f7-4cxr-rv3c, EEF-CVE-2026-43966): HTTP response splitting when structured header values are built from bytes outside the visible ASCII range | `gun`, `cowlib` | `cowlib` 2.22.0 |
| EEF-CVE-2026-113431: `cowlib` HPACK | `cowlib` | `cowlib` 2.22.0 |
| EEF-CVE-2026-121808: the Erlpack codec | `grpc_core` | `grpc_core` 1.1.0, which only `grpc` 1.1.0 requires |

The client never reached any of them: it builds every header it sends from fixed ASCII and
uses the Protobuf codec, never Erlpack. The audit flags the package either way, so the
fix is the upgrade. `grpc` 1.1.0 asks for `gun ~> 2.7.0`, which is why the three move
together.

`client-elixir/mix.exs` declares `{:cowlib, ">= 2.22.0"}`. It is the regression guard: the
advisory data changes daily and needs the network, so no test checks it, and the floor
keeps `mix deps.update` from resolving below the fix.

## Moving to grpc 1.1 and cowlib 2.23

The upgrade changed two things the client rests on, both recorded above (S-0076):

- grpc 1.1 words a lost connection and a lost stream differently, so `Signet.Workload.Connection`
  matches `stream_error:` and no longer `:connection_error:` or `:stream_error:`.
- cowlib 2.22 and later return a data frame from `:cow_http2.parse/1` as
  `{:data, id, fin, data, length}`, so the test server in
  `client-elixir/test/support/fake_signet_server.ex` matches five elements.

## Alternatives considered

- `grpc`'s Mint adapter: pure Elixir, but its connection process has no Unix-socket
  path, and the Workload API is only reachable over one.
- `grpcbox` (Erlang): server-oriented, with hand-written client dispatch over
  `gpb` messages; no generated typed stubs.
