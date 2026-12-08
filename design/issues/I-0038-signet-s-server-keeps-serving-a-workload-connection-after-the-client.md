---
id: I-0038
title: signet's server keeps serving a workload connection after the client certificate on it has expired
class: defect
status: closed
count: 1
first_reported: 2026-12-07T20:36:12Z
last_reported: 2026-12-07T20:36:12Z
updated: 2026-12-08T03:29:09Z
---

# I-0038 signet's server keeps serving a workload connection after the client certificate on it has expired

## Description
signet's server keeps serving a workload connection after the client certificate on it has expired

## Instances

### 2026-12-07T20:36:12Z
Story: S-0044.
Found while working TH-0061, where the operator ruled that expired SVIDs must not be supported. The workload gRPC server (server/internal/server/server.go) checks the client certificate at the TLS handshake only. Its keepalive parameters set MaxConnectionIdle but no MaxConnectionAge, so a connection with traffic is never closed, and calls on it succeed after the SVID expires. S-0044 changes only the TypeScript client, which now closes its own connections at expiry; another client, or a holder of a stolen expired SVID's open connection, is not bound by that. Recommended: have the server refuse calls and end streams once the peer certificate's NotAfter has passed, with a test that holds a connection across the expiry. Checking the other clients (Go, Python, Rust, C#, Elixir) for the same behaviour belongs with it.

## Remediation

Story S-0063 remediates this issue, created from it at 2026-12-07T23:52:35Z.
Closed 2026-12-08T03:29:09Z: signet's server now closes a workload connection when the client certificate on it expires, with no grace period (ADR-0004, server/internal/server/expiry.go). TestWorkloadConnectionEndsAtClientCertificateExpiry holds a connection across the expiry. What the clients still lack is in I-0045, I-0046, I-0047, and I-0048.
