---
id: ADR-0004
title: "signet's server closes a workload connection when the client certificate it was authenticated with expires"
status: accepted
date: 2026-12-08
supersedes: []
superseded_by: []
refines: [ADR-0003]
topics: [server, go]
---

# ADR-0004 signet's server closes a workload connection when the client certificate it was authenticated with expires

## Context

TLS checks the client certificate at the handshake only. The workload listener closed a
connection only when it was idle, so a busy one was served long after its SVID expired
(I-0038). The operator ruled on TH-0061 that an expired SVID is an attack vector, never
something to support. ADR-0003 applied that to the TypeScript client alone, which binds
neither another client nor whoever holds a stolen connection.

## Decision

The workload listener gives each connection an expiry from the handshake and closes the
connection then, with no grace period.

- The expiry is that of the verified chain: its first certificate to expire, the SVID or a
  CA above it. With several verified chains, the one that lasts longest counts, as a new
  handshake would accept it.
- The transport enforces it, in the server's credentials (`server.MTLSCredentials`), not an
  RPC interceptor. A timer closes the TCP connection. Each read and write also checks the
  wall clock, for a host that was suspended or whose clock was set forward.
- Nothing arriving after the expiry is processed, and nothing is sent after it.
- Each handshake has its own TLS configuration, so none is resumed without verification.
- The admin and webhook listeners take no client certificate and do not change.

## Consequences

- Every call and stream still open at the expiry fails with `UNAVAILABLE`: watches, and
  restart locks, which the server releases so that the next waiter gets one.
- A client keeps working only if it connects again with a new SVID, and opens its watches
  and locks again. A client that fixes its certificate when it dials stops working at the
  expiry until it dials again.
- A stream started just before a rotation lasts only as long as the old certificate. SPIRE
  replaces an SVID about halfway through its life.
- A watch is not told of a change made while it was closed. That was true of any dropped
  stream; it now happens at every expiry.
- A request received before the expiry may still be carried out. Its answer is not sent.
- One info log event records each connection closed this way.
- TLS session resumption is no longer possible on the workload listener.
- A caller of `server.New` that passes other credentials gets no expiry.

## Alternatives considered

- `keepalive.MaxConnectionAge`: one value for every connection, not each certificate's, and
  its grace period carries calls past it.
- Interceptors that refuse calls and messages after the expiry: they do not wake a handler
  blocked in `Recv`, such as a held restart lock's, and leave the connection open.
- A context deadline on each stream: the same limit.
- A grace period for calls in flight: data would cross a connection authenticated by an
  expired certificate.
