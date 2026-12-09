---
id: I-0047
title: "The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired"
class: defect
status: closed
count: 1
first_reported: 2026-12-08T03:23:52Z
last_reported: 2026-12-08T03:23:52Z
updated: 2026-12-09T09:36:37Z
---

# I-0047 The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired

## Description
The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired

## Instances

### 2026-12-08T03:23:52Z
Story: S-0063.
Found by S-0063's check of the clients (T-0219), reading code; not run. ADR-0003 makes the TypeScript client carry nothing once either end's certificate has expired, and ADR-0004 makes signet's server end a connection when the client's does. Nothing does so for the server's certificate in the other five: client-go/client.go, client-python/src/signet_client/workload.py, client-rust/src/client.rs, client-csharp/WorkloadConnection.cs, and client-elixir/lib/signet/workload.ex close no connection at either expiry. D-0059 records the operator's ruling that expired SVIDs are not supported.

## Remediation

Story S-0073 remediates this issue, created from it at 2026-12-09T00:36:54Z.
Closed 2026-12-09T09:36:37Z: ADR-0009 gives the rule: each client ends a workload connection one second before the first certificate of either end's chain expires, and makes no handshake with an expired SVID. Go wraps its transport credentials (client-go/expiry.go, TestConnectionEndsBeforeServerCertificateExpires). Rust's connector returns an expiring stream (client-rust/src/expiry.rs, expiry_tests in client.rs). C# does the TLS in a ConnectCallback (client-csharp/ConnectionExpiry.cs, ConnectionExpiryTests.cs). Elixir reads the chain through a verify_fun in Signet.Workload.Rotation (client-elixir/test/signet/workload/connection_test.exs). Python's TLS bridge reads the verified chain and cuts the connection (client-python/tests/test_workload_expiry.py, test_tls_bridge.py). Each test uses a real handshake against a server whose certificate expires within seconds, holds a call across the expiry, and then reaches a server with a new certificate.
