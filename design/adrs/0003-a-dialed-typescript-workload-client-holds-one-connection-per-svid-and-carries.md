---
id: ADR-0003
title: "A dialed TypeScript workload client holds one connection per SVID and carries nothing once either end's certificate has expired"
status: accepted
date: 2026-12-07
supersedes: []
superseded_by: []
refines: [ADR-0002]
---

# ADR-0003 A dialed TypeScript workload client holds one connection per SVID and carries nothing once either end's certificate has expired

## Context

ADR-0002 fed each new SVID to grpc-js through its certificate provider, which changes what
the next handshake presents and nothing else. An established connection kept carrying calls
after its SVID expired. A Workload API outage left the expired SVID in use. The operator
rejected both on TH-0061: the client rotates, and an expired SVID is an attack vector, never
something the client relies on.

## Decision

A dialed client's channel holds one underlying grpc-js channel, and so one connection, per
SVID. This replaces the certificate provider paragraph of ADR-0002; the Workload API stream
stays on `node:http2`.

- A new SVID takes new calls as it arrives. The connection before it closes when its calls
  end.
- A connection's life ends at the earlier expiry of the client's SVID and the server's
  certificate, less one second. Calls still running then are cancelled with `UNAVAILABLE`,
  and no later message is sent or delivered.
- With no unexpired SVID, a call fails without any handshake.
- An SVID that arrives already expired is refused.
- Credentials that can be bound to a caller's own channel are not exposed.
  `dialWorkloadClient` dials any generated client instead.

## Consequences

- A stream or restart lock that outlives its connection's certificate fails and must be
  opened again. SPIRE replaces an SVID about halfway through its life, so a stream started
  just before a rotation has about half the SVID's lifetime left.
- `workloadChannelCredentials` and `credentialsFromSVID`, released in 0.9.0, are removed.
- The experimental certificate provider API is no longer used.
- The client implements grpc-js's channel interface, so a change to that interface is a
  change to this client. The tests use real handshakes, which would catch it.
- The rule binds this client alone. signet's server does not close a connection when the
  client certificate on it expires.

## Alternatives considered

- Keep the certificate provider and drop connections on a timer: grpc-js offers no way to
  close one channel's connection and keep the channel.
- Let calls in flight finish after the expiry: data would still cross a connection
  authenticated by an expired certificate.
- Keep the credential functions beside the rotating channel: bare `ChannelCredentials`
  cannot close a connection at expiry.
