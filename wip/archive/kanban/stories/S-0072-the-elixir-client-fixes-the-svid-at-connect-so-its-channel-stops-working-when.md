---
id: S-0072
type: story
nature: remediation
title: The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry
status: done
owner: alex
created: 2026-12-09T00:36:53Z
updated: 2026-12-09T04:27:00Z
transitions:
  - to: ready
    at: 2026-12-09T01:10:54Z
    by: alex
  - to: in-progress
    at: 2026-12-09T01:11:03Z
    by: agent-S-0072
  - to: review
    at: 2026-12-09T01:54:21Z
    by: agent-S-0072
  - to: in-progress
    at: 2026-12-09T04:24:15Z
    by: flai
  - to: review
    at: 2026-12-09T04:25:49Z
    by: agent-S-0072
  - to: done
    at: 2026-12-09T04:27:00Z
    by: alex
tags: [client-elixir]
topics: [client-elixir, spiffe, security]
touches: [client-elixir/lib/signet/workload.ex, client-elixir/lib/signet/workload/connection.ex, client-elixir/lib/signet/spiffe/x509_source.ex, client-elixir/lib/signet/spiffe/x509_context.ex, client-elixir/test/signet/workload/connection_test.exs, client-elixir/test/signet/spiffe/x509_source_test.exs, client-elixir/test/signet/spiffe/x509_context_test.exs, client-elixir/test/support/test_certs.ex, client-elixir/test/support/fake_workload_api.ex, client-elixir/test/support/fake_signet_server.ex, client-elixir/README.md, docs/users/elixir-client.md, docs/users/index.md, design/tech/grpc-elixir.md, design/adrs/README.md, design/system/overview.md, design/issues/I-0046-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md, design/issues/summary.md, client-elixir/lib/signet/workload/rotation.ex, design/adrs/0008-a-dialed-elixir-workload-channel-holds-one-connection-per-svid-under-a-grpc.md, design/issues/I-0057-mix-hex-audit-reports-two-high-advisories-on-the-elixir-client-s-grpc-core-and.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 2695
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 2
      work: 48
  models:
    - model: claude-sonnet-5-5
      input: 212
      output: 146165
      cache_read: 18888571
      cache_write: 960362
      cost: 6.4884
  strategic:
    - kind: planner
      seconds: 45
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 63
          output: 4121
          cache_read: 5135534
          cache_write: 41041
          cost: 0.9777
    - kind: orchestrator
      seconds: 30
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 15
          output: 148
          cache_read: 362446
          cache_write: 116338
          cost: 0.3121
cost_of_delay:
  inputs:
    time_lost_per_cycle: 30m
    by: orchestrator
    at: 2026-12-09T00:42:54Z
  value: 75
  by: planner-S-0072
  at: 2026-12-09T00:43:08Z
forecast:
  duration: 45m
  delivery: 2026-12-09T02:39:00Z
  basis: "Its own forecast of 45m; 5th in the pull order with an in-progress limit of 4, behind S-0068, S-0069, S-0070 and S-0071."
  by: flai
  at: 2026-12-09T01:10:31Z
finalized:
  by: alex
  at: 2026-12-09T01:10:52Z
---
# S-0072 The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry

## Goal

This story remediates [I-0046](../../../design/issues/I-0046-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md), "The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0046 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0046 is closed with `flai issue close I-0046 --reason` saying what fixed it

## Tasks
- T-0241 Reproduce the dead Elixir channel with short-lived SVIDs and a test server that closes at their expiry
- T-0244 Make the Elixir X.509 source know each SVID's expiry, offer no expired one, and tell subscribers of a new one
- T-0249 Keep one connection per SVID under the channel Signet.Workload.connect returns, and record the decision
- T-0252 Document that the Elixir workload channel follows SVID rotation, and what the caller still does
- T-0255 Close I-0046 with what fixed it

## Notes

### Planning

Proposed solution: the channel `Signet.Workload.connect` returns stays the same to the caller and holds one connection per SVID beneath it, as ADR-0003 does for TypeScript. The X.509 source offers no expired SVID and tells the channel of each new one. gun reconnects with the TLS options it was opened with, so new options need a new connection. That shape is read from `grpc` 1.0.5's `:adapter` option and has not been run.

Not in scope: the server certificate's expiry (I-0047, S-0073) and changes missed while a watch is closed (I-0048, S-0074).

`after`: none. The story reads no unmerged story's output; what it builds on, ADR-0003 and ADR-0004, is on main.

Touches. The story declared none. No folder touch is kept.

| Touch | From |
|-------|------|
| `client-elixir/lib/signet/workload.ex`, `lib/signet/spiffe/x509_source.ex` | design: I-0046 names them |
| `lib/signet/spiffe/x509_context.ex` | layout: it holds the identity and no expiry |
| `lib/signet/workload/connection.ex` | layout: new module, name predicted |
| `test/signet/workload_test.exs`, `workload/connection_test.exs`, `spiffe/x509_source_test.exs`, `spiffe/x509_context_test.exs` | layout |
| `test/support/test_certs.ex`, `fake_workload_api.ex`, `fake_signet_server.ex` | layout; the last is new |
| `client-elixir/mix.exs`, `mix.lock` | layout: only if the test server adds `grpc_server` |
| `client-elixir/README.md`, `docs/users/index.md`, `docs/users/elixir-client.md` | design: each says what a connection does on rotation or expiry; the last also co-change |
| `design/tech/grpc-elixir.md` | design: what the client relies on in `grpc` |
| `design/adrs/README.md`, `design/system/overview.md` | design: the new ADR is listed there |
| I-0046's file, `design/issues/summary.md` | design: criterion 2 |

`flai touches suggest` also listed `system-flow.yaml`, `client-erlang/README.md`, and scripts. They are left out: no task changes the build or the tiers. `restart/watcher.ex` and `restart/lock.ex` are left out: they keep the channel, which stays valid.

Figures:

- Forecast 45m, delivery 2026-12-09T01:56:00Z. flai gave 30m and 01:41:00Z. Raised by 15m for the test server and adapter, which have no precedent in this client.
- Cost of delay 75 USD a week, as `flai cod` gives it: 30m of time lost per weekly cycle at 150 USD an hour. Not adjusted. The orchestrator set the input on 2026-12-09, as recommended on TH-0093.
- 2026-12-09T04:24:15Z: moved to in-progress: rebase and resolve job S-0072-20261209T042415Z: the rebase of story/S-0072 onto main stopped on conflicts in docs/users/index.md, which flai aborted, so the branch is as it was; its agent settles it in the worktree and syncs it with flai stream sync S-0072
