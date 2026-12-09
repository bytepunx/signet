---
id: I-0047
title: "The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired"
class: defect
status: open
count: 1
first_reported: 2026-12-08T03:23:52Z
last_reported: 2026-12-08T03:23:52Z
updated: 2026-12-09T00:36:54Z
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
