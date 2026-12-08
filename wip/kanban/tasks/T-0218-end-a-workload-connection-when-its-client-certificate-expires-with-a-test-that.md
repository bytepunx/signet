---
id: T-0218
type: task
nature: remediation
title: End a workload connection when its client certificate expires, with a test that holds one across the expiry
status: done
parent: S-0063
owner: alex
created: 2026-12-07T23:56:44Z
updated: 2026-12-08T03:21:48Z
transitions:
  - to: ready
    at: 2026-12-08T03:13:11Z
    by: agent-S-0063
  - to: in-progress
    at: 2026-12-08T03:13:11Z
    by: agent-S-0063
  - to: done
    at: 2026-12-08T03:21:48Z
    by: agent-S-0063
stream: S-0063
tags: [server]
touches: [server/internal/server/server.go, server/internal/server/expiry.go, server/internal/server/expiry_test.go, design/adrs/README.md, design/adrs/0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md]
usage:
  source: log
  seconds: 517
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 25
      output: 12740
      cache_read: 2046473
      cache_write: 64239
      cost: 0.5423
---
# T-0218 End a workload connection when its client certificate expires, with a test that holds one across the expiry

## Work

First write a test that does a real mTLS handshake with a short-lived client SVID against the workload listener, keeps the connection busy past `NotAfter`, and fails today because calls still succeed. `TestSPIFFEIDFromContext_RealMTLSHandshake` in `server/internal/auth/auth_test.go` builds the CA and SVIDs to start from; the workload tests in `server_test.go` use insecure credentials and cannot show this.

Then make the workload listener close each connection at the `NotAfter` of the client certificate it was authenticated with. No call is served and no stream carries a message after that. The admin and webhook listeners take no client certificate and do not change.

Two things the code imposes:

- go-spiffe's `AuthInfo` exposes only the peer's SPIFFE ID, so the expiry needs another route out of the handshake, such as a wrapping `Authorizer` or the server's own `tls.Config`. If that changes the `AuthInfo` type, keep `SPIFFEIDFromContext` working on a real handshake.
- A deadline on the stream's context alone does not wake a handler blocked in `Recv`, as the restart lock's can be. Closing the connection does.

Record the decision with `flai adr new --commit`: it extends the rule of ADR-0003 to the server, which ADR-0003 says does not follow it.

This task waits for no other.

## Done when

- A test with a real handshake shows that after the client certificate's `NotAfter` a unary call on the old connection does not reach its handler, and an open watch stream and a held restart lock end.
- The restart lock held by such a connection is released.
- A connection whose certificate has not expired is not closed, and a client that has a new SVID connects again and is served.
- An accepted ADR records where the server enforces the expiry and what a client sees.
- The server's tests and lint pass.

## Notes
