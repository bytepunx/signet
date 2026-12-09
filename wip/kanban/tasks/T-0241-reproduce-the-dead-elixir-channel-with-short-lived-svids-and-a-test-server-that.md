---
id: T-0241
type: task
nature: remediation
title: Reproduce the dead Elixir channel with short-lived SVIDs and a test server that closes at their expiry
status: done
parent: S-0072
owner: alex
created: 2026-12-09T00:40:31Z
updated: 2026-12-09T01:20:52Z
transitions:
  - to: ready
    at: 2026-12-09T01:11:25Z
    by: agent-S-0072
  - to: in-progress
    at: 2026-12-09T01:11:25Z
    by: agent-S-0072
  - to: done
    at: 2026-12-09T01:20:52Z
    by: agent-S-0072
stream: S-0072
tags: [client-elixir]
touches: [client-elixir/test/support/test_certs.ex, client-elixir/test/support/fake_signet_server.ex, client-elixir/test/signet/workload/connection_test.exs, client-elixir/test/support/fake_workload_api.ex]
usage:
  source: log
  seconds: 567
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 36
      output: 28286
      cache_read: 2958433
      cache_write: 139727
      cost: 0.9983
---
# T-0241 Reproduce the dead Elixir channel with short-lived SVIDs and a test server that closes at their expiry

## Work

I-0046 was found by reading code and has not been run. Run it first.

- Give `Signet.TestCerts` a way to mint a client SVID that expires a few seconds from now, under the same root as the server's certificate.
- Add a test server that speaks gRPC over mTLS, serves a unary call and a bundle watch, and closes each connection when the client certificate on it expires, as ADR-0004 says signet does. No gRPC server exists in the client's tests today: `workload_test.exs` runs a bare `:ssl` listener. Adding `grpc_server` as a test-only dependency is the expected route; use another if it is simpler.
- Write a test that connects with `Signet.Workload.connect` and a `FakeWorkloadAPI` that rotates the SVID, waits past the first SVID's expiry, and shows that the channel no longer serves a call although the source holds a new SVID.

The test records the defect as it stands, so the test tier stays green. The task that fixes the channel turns its assertion round.

This task waits for no other.

## Done when

- A test goes through `Signet.Workload.connect` and a generated stub, and shows a call served before the first SVID's expiry and refused or timed out after it.
- The same test shows a fresh `connect` with the rotated SVID is served by the same server.
- The Elixir client's tests pass.
- If the run shows that gun behaves other than I-0046 says, the narrative records what it does.

## Notes
