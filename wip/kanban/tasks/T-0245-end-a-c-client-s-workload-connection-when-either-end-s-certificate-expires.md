---
id: T-0245
type: task
nature: remediation
title: "End a C# client's workload connection when either end's certificate expires"
status: done
parent: S-0073
owner: alex
created: 2026-12-09T00:40:40Z
updated: 2026-12-09T04:54:26Z
transitions:
  - to: ready
    at: 2026-12-09T04:42:44Z
    by: agent-S-0073
  - to: in-progress
    at: 2026-12-09T04:42:44Z
    by: agent-S-0073
  - to: done
    at: 2026-12-09T04:54:26Z
    by: agent-S-0073
stream: S-0073
tags: [client-csharp]
touches: [client-csharp/WorkloadConnection.cs, client-csharp/ConnectionExpiry.cs, client-csharp/SignetClient.Tests/ConnectionExpiryTests.cs, client-csharp/SignetClient.Tests/SignetClient.Tests.csproj, client-csharp/README.md]
after: [T-0240]
usage:
  source: log
  seconds: 702
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 32
      output: 17451
      cache_read: 1436041
      cache_write: 60130
      cost: 0.4923
---
# T-0245 End a C# client's workload connection when either end's certificate expires

## Work

- Waits for T-0240, whose ADR gives the rule and the mechanism.
- On the `SocketsHttpHandler` that `DialWorkloadAsync` builds, bound each connection by the earlier expiry of the client's SVID and the server's chain.
- Refuse a handshake when the current SVID has expired. A later reconnect takes the current SVID and the server's current certificate.
- Say so in `client-csharp/README.md`.

## Done when

- A test with a real handshake holds a connection across the server certificate's expiry, with the client's SVID still valid: calls on it fail, and nothing is delivered after it. The test fails without the change.
- The same channel connects again to a server that presents a new certificate.
- `flai test client-csharp` passes.

## Notes
