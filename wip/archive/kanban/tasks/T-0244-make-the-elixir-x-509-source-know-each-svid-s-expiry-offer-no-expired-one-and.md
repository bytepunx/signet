---
id: T-0244
type: task
nature: remediation
title: Make the Elixir X.509 source know each SVID's expiry, offer no expired one, and tell subscribers of a new one
status: done
parent: S-0072
owner: alex
created: 2026-12-09T00:40:37Z
updated: 2026-12-09T01:23:43Z
transitions:
  - to: ready
    at: 2026-12-09T01:20:54Z
    by: agent-S-0072
  - to: in-progress
    at: 2026-12-09T01:20:54Z
    by: agent-S-0072
  - to: done
    at: 2026-12-09T01:23:43Z
    by: agent-S-0072
stream: S-0072
tags: [client-elixir]
touches: [client-elixir/lib/signet/spiffe/x509_source.ex, client-elixir/lib/signet/spiffe/x509_context.ex, client-elixir/lib/signet/workload.ex, client-elixir/test/signet/spiffe/x509_source_test.exs, client-elixir/test/signet/spiffe/x509_context_test.exs, client-elixir/test/support/fake_workload_api.ex]
after: [T-0241]
usage:
  source: log
  seconds: 169
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 17
      output: 11998
      cache_read: 1550501
      cache_write: 78833
      cost: 0.5326
---
# T-0244 Make the Elixir X.509 source know each SVID's expiry, offer no expired one, and tell subscribers of a new one

## Work

The second half of I-0046: `Signet.Spiffe.X509Source` keeps the last identity current while the Workload API stream is down and never checks its expiry, so a new connection can take an expired SVID.

- Give `Signet.Spiffe.X509Context` the expiry of its identity: the first certificate of the chain to expire.
- Make the source offer no expired identity, and refuse one that arrives already expired, as ADR-0003 does for TypeScript.
- Let a process subscribe to the source and be told of each new identity.
- Make `connect` answer an error, with no handshake, when the source holds no unexpired identity.
- Let `FakeWorkloadAPI` push a later SVID when a test asks, so a test chooses when the rotation happens.

This task waits for T-0241, which gives it SVIDs that expire during a test. The fix of the channel builds on the expiry and the subscription.

## Done when

- Tests show that an expired identity is not offered, one that arrives expired is refused, and a subscriber is told of a rotation.
- A test shows `connect` returns an error and opens no connection when no unexpired SVID is held.
- The source's moduledoc says what it does with an expired identity.
- The Elixir client's tests pass.

## Notes
