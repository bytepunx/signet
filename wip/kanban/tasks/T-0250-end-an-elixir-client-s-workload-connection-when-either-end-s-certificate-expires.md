---
id: T-0250
type: task
nature: remediation
title: End an Elixir client's workload connection when either end's certificate expires
status: done
parent: S-0073
owner: alex
created: 2026-12-09T00:40:46Z
updated: 2026-12-09T04:54:28Z
transitions:
  - to: ready
    at: 2026-12-09T04:42:44Z
    by: agent-S-0073
  - to: in-progress
    at: 2026-12-09T04:42:44Z
    by: agent-S-0073
  - to: done
    at: 2026-12-09T04:54:28Z
    by: agent-S-0073
stream: S-0073
tags: [client-elixir]
touches: [client-elixir/lib/signet/workload.ex, client-elixir/lib/signet/workload/connection.ex, client-elixir/test/signet/workload/connection_test.exs, client-elixir/test/support/fake_signet_server.ex, client-elixir/test/support/test_certs.ex, client-elixir/README.md, design/tech/grpc-elixir.md]
after: [T-0240]
usage:
  source: log
  seconds: 704
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 61
      output: 33111
      cache_read: 2724757
      cache_write: 114091
      cost: 0.9341
---
# T-0250 End an Elixir client's workload connection when either end's certificate expires

## Work

- Waits for T-0240, whose ADR gives the rule and the mechanism.
- Start from the connection per SVID that S-0072 left in `client-elixir/lib/signet/workload/connection.ex`, and its test server. Add the server certificate's expiry only.
- Bound each connection by the earlier expiry of the client's SVID and the server's chain. gun reconnects by itself, so the bound must hold for each handshake it makes.
- Say so in `client-elixir/README.md`, and record in `design/tech/grpc-elixir.md` anything new the client relies on in `grpc` or gun.

## Done when

- A test with a real handshake holds a connection across the server certificate's expiry, with the client's SVID still valid: calls on it fail, and nothing is delivered after it. The test fails without the change.
- A call made afterwards reaches a server that presents a new certificate.
- `flai test client-elixir` passes.

## Notes
