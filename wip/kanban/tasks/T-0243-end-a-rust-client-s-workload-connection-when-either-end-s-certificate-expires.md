---
id: T-0243
type: task
nature: remediation
title: End a Rust client's workload connection when either end's certificate expires
status: done
parent: S-0073
owner: alex
created: 2026-12-09T00:40:37Z
updated: 2026-12-09T04:54:24Z
transitions:
  - to: ready
    at: 2026-12-09T04:42:43Z
    by: agent-S-0073
  - to: in-progress
    at: 2026-12-09T04:42:43Z
    by: agent-S-0073
  - to: done
    at: 2026-12-09T04:54:24Z
    by: agent-S-0073
stream: S-0073
tags: [client-rust]
touches: [client-rust/src/client.rs, client-rust/src/expiry.rs, client-rust/src/lib.rs, client-rust/Cargo.toml, client-rust/README.md]
after: [T-0240]
usage:
  source: log
  seconds: 701
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 78
      output: 43100
      cache_read: 3432288
      cache_write: 148122
      cost: 1.2024
---
# T-0243 End a Rust client's workload connection when either end's certificate expires

## Work

- Waits for T-0240, whose ADR gives the rule and the mechanism.
- In `dial_workload`'s connector, wrap each TLS stream so that it carries nothing after the earlier expiry of the client's SVID and the server's chain.
- Refuse a handshake when the current SVID has expired. A later reconnect takes the current SVID and the server's current certificate.
- Add any test dependency to `client-rust/Cargo.toml`, and update `client-rust/README.md`.

## Done when

- A test with a real handshake holds a connection across the server certificate's expiry, with the client's SVID still valid: calls on it fail, and nothing is delivered after it. The test fails without the change.
- The same channel connects again to a server that presents a new certificate.
- `flai test client-rust` passes, with the `spiffe-workload` feature on and off.

## Notes
