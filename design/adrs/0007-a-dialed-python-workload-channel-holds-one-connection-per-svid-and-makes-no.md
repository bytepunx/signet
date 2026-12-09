---
id: ADR-0007
title: A dialed Python workload channel holds one connection per SVID and makes no call on an expired one
status: accepted
date: 2026-12-09
supersedes: []
superseded_by: []
refines: [ADR-0004]
topics: [client-python, python, spiffe, security]
---

# ADR-0007 A dialed Python workload channel holds one connection per SVID and makes no call on an expired one

## Context

signet's server closes a workload connection when the client certificate on it expires
([ADR-0004](0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md)).
The Python client copied the SVID into static channel credentials at dial, so its channel
stopped working at that expiry (I-0045). grpc-python fixes a channel's client certificate
when the channel is made.
[ADR-0003](0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md)
settled the same question for TypeScript.

## Decision

`dial_workload` returns one `grpc.Channel` that holds an underlying channel, and so one
connection, per SVID and trust bundle. It follows ADR-0003 for the client's own SVID.

- Each call reads the source's current SVID when it is invoked, so a stub made once follows
  every rotation.
- A rotation cuts no call. The earlier connection closes one second before the first
  certificate of its SVID's chain expires, which ends the calls still on it.
- With no unexpired SVID, a call raises an `UNAVAILABLE` `grpc.RpcError` and opens no
  connection. Dialing then fails with `SignetError`.
- The wall clock is read at each call, and at least once a second while a connection is
  open.

The server certificate's expiry is not watched here. That is I-0047.

## Consequences

- A stream or restart lock still open at its SVID's expiry ends and must be opened again.
- A source that cannot be read, such as one closed by a Workload API error, fails calls even
  while the last SVID is unexpired.
- Calls cut at an expiry end with `CANCELLED`, which is what closing a grpc-python channel
  gives. The TypeScript client gives `UNAVAILABLE`.
- An earlier connection stays open until its SVID expires, even when idle. The TypeScript
  client closes it when its calls end.
- Messages on an open stream are not each checked against the clock.
- With no unexpired SVID, `future()` and streaming calls raise at once instead of returning
  a failed call.
- The client implements grpc's channel interface, so a change to that interface is a change
  to this client.

## Alternatives considered

- Dynamic server or channel certificate configuration: grpc-python offers it for servers
  only.
- Dialing again on a timer inside `dial_workload`: the caller's stubs stay bound to the old
  channel.
- Wrapping every call to close an idle connection early or to give `UNAVAILABLE` at an
  expiry: much more of grpc's call interface to reproduce, for connections that expire
  anyway.
