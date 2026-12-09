---
id: S-0080
type: story
nature: remediation
title: The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host
status: done
owner: alex
created: 2026-12-09T06:12:07Z
updated: 2026-12-09T18:24:09Z
transitions:
  - to: ready
    at: 2026-12-09T09:28:21Z
    by: alex
  - to: in-progress
    at: 2026-12-09T09:28:25Z
    by: agent-S-0080
  - to: review
    at: 2026-12-09T09:35:54Z
    by: agent-S-0080
  - to: in-progress
    at: 2026-12-09T15:14:53Z
    by: flai
  - to: review
    at: 2026-12-09T18:22:28Z
    by: agent-S-0080
  - to: done
    at: 2026-12-09T18:24:09Z
    by: alex
blocked:
  - from: 2026-12-09T15:17:02Z
    until: 2026-12-09T18:07:28Z
    reason: awaiting the operator on TH-0105
tags: [client-elixir]
touches: [client-elixir/test/signet/workload/connection_test.exs, design/issues/I-0058-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1476
  priced_by: harness
  empty_wakes: 1
  turns:
    - day: 2026-12-09
      ceremony: 1
      empty_wakes: 1
      hand_edits: 1
      work: 50
  models:
    - model: claude-sonnet-5-5
      input: 120
      output: 11994
      cache_read: 7122176
      cache_write: 415660
      cost: 2.495
  strategic:
    - kind: planner
      seconds: 83
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 38
          output: 11816
          cache_read: 1071007
          cache_write: 75421
          cost: 0.527
    - kind: orchestrator
      seconds: 36
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 33
          output: 277
          cache_read: 738367
          cache_write: 202946
          cost: 0.6203
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: flai
    at: 2026-12-09T06:12:07Z
  value: 12.5
  by: planner-S-0080
  at: 2026-12-09T06:13:46Z
forecast:
  duration: 15m
  delivery: 2026-12-09T11:13:00Z
  basis: "Its own forecast of 15m; 4th in the pull order with an in-progress limit of 4, behind S-0073, S-0068, S-0070 and S-0079."
  by: flai
  at: 2026-12-09T09:27:51Z
finalized:
  by: alex
  at: 2026-12-09T09:28:12Z
---
# S-0080 The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host

## Goal

This story remediates [I-0058](../../../design/issues/I-0058-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md), "The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0058 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0058 is closed with `flai issue close I-0058 --reason` saying what fixed it

## Tasks
- T-0297 Give the connection test's short SVIDs a 12 s life and its waits room for it
- T-0298 Close I-0058 with what fixed it

## Notes

Cost of delay inputs set by flai from I-0058. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-09T05:32:56Z, 0 days before this story; under one cycle counts as one).

### Planning

Cause, from the code: `client-elixir/test/signet/workload/connection_test.exs` issues its short SVIDs with `@short 6` and connects after. `Signet.Workload.Rotation` closes a connection `@margin_s 1` s before the SVID's expiry and refuses one with no unexpired SVID (its `init` stops with "no unexpired X.509-SVID from the SPIFFE workload API"). So the test has 5 s from issuing the SVID to the end of `Workload.connect`, which starts the fake Workload API, the source, and the gRPC connection. The module is `async: true`, and the close-out runs the other tiers meanwhile; a host that stalls the test for 5 s fails it. The same test passed when run again, so the flake is the test's, not the client's.

Proposal (the issue recommends none): widen the test's window and leave the client unchanged.

- `@short` from 6 to 12, so a SVID has 11 s before its connection closes. The tests that use it run `async`, so the file takes about 6 s longer, not 6 s per test.
- The `assert_receive` waits of 15_000 ms that follow a connection's close or a rotation (in the tests for the close ahead of expiry, the bundle watch, and the restart lock) go to 25_000 ms, so they outlast the longer lifetime.
- Rejected: a client option for the margin, since it would change the client for a test's sake; a retry of the test, which hides the flake; an `after` on S-0073, which touches the same test file but writes nothing this story reads, so a trial merge judges it.
- No test reproduces the cause: it needs a host stalled past 5 s, and a test that sleeps that long only slows the suite. The acceptance check is the file passing alone and under CPU load (for example, several `mix test` runs at once).

Touches: `client-elixir/test/signet/workload/connection_test.exs` is from the code (the failing test's file). `flai touches suggest` on it listed `client-elixir/test/support/fake_signet_server.ex` at 100% co-change, but the change needs no edit there, so it is left out. The issue file and `design/issues/summary.md` are from layout: `flai issue close` rewrites them. No folder touch is kept.

Forecast and cost of delay: `flai forecast` gave 2m (median 59 s per unit of size over 7 done remediation stories, size 2). One task edits constants and timeouts in one file, but the stress runs take minutes of wall time, so the forecast is raised to 15m. `flai cod` gave 12.50 USD a week from the operator's input of 5m time lost per cycle; it stands.
- 2026-12-09T15:14:53Z: moved to in-progress: flai serve's kluster deploy of S-0080 failed at the up step, at commit 62b12c978fe1
