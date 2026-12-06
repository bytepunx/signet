---
id: S-0039
type: story
nature: remediation
title: A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier
status: done
owner: alex
created: 2026-12-06T08:56:12Z
updated: 2026-12-06T22:38:34Z
transitions:
  - to: ready
    at: 2026-12-06T21:36:46Z
    by: alex
  - to: in-progress
    at: 2026-12-06T21:36:48Z
    by: agent
  - to: review
    at: 2026-12-06T22:38:14Z
    by: agent-S-0039
  - to: done
    at: 2026-12-06T22:38:34Z
    by: alex
tags: [client-elixir]
touches: [client-elixir/test/test_helper.exs, client-elixir/test/signet/restart/lock_test.exs, client-elixir/test/signet/restart_test.exs, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/summary.md, client-elixir/test/support/fake_restart_streams.ex, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/I-0022-the-close-out-keeps-only-the-tail-of-scripts-test-sh-so-a-component-that-fails.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 3687
  priced_by: harness
  turns:
    - day: 2026-12-06
      work: 80
  models:
    - model: claude-sonnet-5-5
      input: 202
      output: 42264
      cache_read: 15062305
      cache_write: 252033
      cost: 2.8632
  strategic:
    - kind: orchestrator
      seconds: 14
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 6
          output: 47
          cache_read: 117527
          cache_write: 44642
          cost: 0.1105
cost_of_delay:
  inputs:
    time_lost_per_cycle: 4m
    by: flai
    at: 2026-12-06T08:56:12Z
  value: 10
  by: alex
  at: 2026-12-06T21:36:42Z
forecast:
  duration: 30m
  delivery: 2026-12-06T23:00:00Z
  basis: one test-config change and a stress reproduction, plus the close-out tier
  by: alex
  at: 2026-12-06T21:36:42Z
finalized:
  by: alex
  at: 2026-12-06T21:36:46Z
---
# S-0039 A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier

## Goal

This story remediates [I-0015](../../../design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md), "A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0015 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0015 is closed with `flai issue close I-0015 --reason` saying what fixed it

## Tasks
- T-0140 Raise ExUnit's receive timeout so the lock tests stop failing under a loaded host, with a stress run that reproduced it
- T-0141 Close I-0015 with what fixed it

## Notes

Cost of delay inputs set by flai from I-0015. time_lost_per_cycle 4m: 8m per occurrence × 2 occurrences ÷ 4 cycles of 168h (first reported 2026-11-08T01:05:14Z, 28.3 days before this story).
