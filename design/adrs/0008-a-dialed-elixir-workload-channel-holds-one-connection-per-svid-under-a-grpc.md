---
id: ADR-0008
title: "A dialed Elixir workload channel holds one connection per SVID, under a gRPC adapter of its own, and closes each before that SVID expires"
status: accepted
date: 2026-12-09
supersedes: []
superseded_by: []
refines: [ADR-0004]
---

# ADR-0008 A dialed Elixir workload channel holds one connection per SVID, under a gRPC adapter of its own, and closes each before that SVID expires

## Context

`Signet.Workload.connect` built the TLS options once, and gun reconnects with the options it
was opened with. signet closes a connection when the client certificate on it expires
(ADR-0004), so the channel stopped working then (I-0046). The X.509 source also kept an
expired SVID current while the Workload API stream was down. A new SVID can only arrive on a
new connection, and the caller, its watcher, and its restart lock all hold the channel.

## Decision

The channel the caller holds stays the same. Its client adapter is
`Signet.Workload.Connection`, which sends each call and stream on one of the connections
`Signet.Workload.Rotation` holds, one per SVID, over grpc's gun adapter. This applies to the
Elixir client what ADR-0003 decided for TypeScript's own SVID, with one difference noted
below.

- A new connection is opened as each new SVID arrives. New calls go to it once it is up.
  A stream stays on the connection it was opened on.
- A connection is closed one second before its SVID expires. Calls still on it then fail
  with `UNAVAILABLE`.
- An older connection is not closed when its calls end, as ADR-0003's is, only at that
  deadline: grpc 1.0.5 gives an adapter no reliable sign that a stream ended, since a
  server stream need never be read to its end.
- With no unexpired SVID, a call fails with `UNAVAILABLE` and nothing is dialed.
- The X.509 source offers no expired SVID and refuses one that arrives expired.
- gun's own reconnection is off. The next call opens another connection.

## Consequences

- `connect/4` and `disconnect/2` keep their signatures. A caller no longer connects again
  for a new SVID.
- `connect/4` makes one attempt to reach signet, where gun retried for a few seconds, and
  the `:retry` adapter option is ignored. A retry inside a dial holds the supervisor under
  which every gRPC connection in the VM starts.
- `Signet.Spiffe.X509Source.current/1` returns `nil` once the SVID has expired.
- A restart lock held across the deadline sends `lock_lost`, and a watcher reopens its
  stream on the new connection.
- The adapter rests on grpc behaviour that grpc does not promise, listed in
  [grpc-elixir.md](../tech/grpc-elixir.md). The tests use real handshakes.
- The server certificate's expiry is not covered (I-0047).

## Alternatives considered

- Connect again inside the caller on each rotation: the watcher and the lock keep the
  channel they were given.
- Let gun reconnect with new TLS options: it takes them as a value when it is opened, and
  reconnects only once the connection is lost, so a call in flight at the expiry would ride
  an expired SVID.
- Keep gun's own reconnection on each connection: a dial that retries holds the supervisor
  every other connect waits on.
