---
id: T-0249
type: task
nature: remediation
title: Keep one connection per SVID under the channel Signet.Workload.connect returns, and record the decision
status: done
parent: S-0072
owner: alex
created: 2026-12-09T00:40:44Z
updated: 2026-12-09T01:50:08Z
transitions:
  - to: ready
    at: 2026-12-09T01:23:44Z
    by: agent-S-0072
  - to: in-progress
    at: 2026-12-09T01:23:44Z
    by: agent-S-0072
  - to: done
    at: 2026-12-09T01:50:08Z
    by: agent-S-0072
stream: S-0072
tags: [client-elixir]
touches: [client-elixir/lib/signet/workload.ex, client-elixir/lib/signet/workload/connection.ex, client-elixir/test/signet/workload/connection_test.exs, client-elixir/test/support/fake_signet_server.ex, design/tech/grpc-elixir.md, design/adrs/README.md, design/system/overview.md, client-elixir/lib/signet/workload/rotation.ex, design/adrs/0008-a-dialed-elixir-workload-channel-holds-one-connection-per-svid-under-a-grpc.md]
after: [T-0244]
usage:
  source: log
  seconds: 1584
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 62
      output: 42984
      cache_read: 5554681
      cache_write: 282420
      cost: 1.9081
---
# T-0249 Keep one connection per SVID under the channel Signet.Workload.connect returns, and record the decision

## Work

gun takes its TLS options as a value and reconnects with the ones it was opened with, so a new SVID can only arrive on a new connection. The channel the caller holds must stay the same: the watcher, the lock, and the caller's own stubs all keep it.

- Recommended shape, following ADR-0003: a process per workload channel subscribes to the source, opens a new connection for each new SVID, and sends new calls and streams to it. A client adapter of signet's own, passed to `GRPC.Stub.connect` with `:adapter`, can do that over the gun adapter.
- The connection before a rotation closes when its calls end, or at its SVID's expiry. Calls still running then fail with `UNAVAILABLE`.
- With no unexpired SVID, a call fails without a handshake. A later SVID makes the channel work again.
- `connect/4` and `disconnect/2` keep their signatures. `disconnect` closes every connection the process holds.
- If the grpc library does not allow this shape, say so on a thread before changing the public API.
- Turn round the assertion of T-0241's test, and add the cases below.
- Update the moduledoc of `Signet.Workload`, which says the connection presents the SVID current when it is opened.

The server certificate's expiry is not part of this task: it is I-0047, story S-0073.

Record the decision with `flai adr new --commit`, and what the client now relies on in `grpc` in `design/tech/grpc-elixir.md`, with any test dependency T-0241 added.

This task waits for T-0244, whose expiry and subscription it builds on.

## Done when

- A test holds one channel past the first SVID's expiry and a call on it is served with the new SVID.
- A bundle watch started on the channel is opened again after the expiry and reports a later change.
- A restart lock held on the old connection sends `lock_lost` at the expiry, and the lock can be taken again on the same channel.
- A test shows that with the Workload API down past the expiry a call fails with no handshake.
- An accepted ADR records the connection per SVID, and the Elixir client's tests pass.

## Notes
