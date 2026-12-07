---
id: S-0041
type: story
nature: remediation
title: AcquireRestartLock returns nil instead of context.Canceled for a cancelled queued waiter, because its eofCh case races ctx.Done
status: done
owner: alex
created: 2026-12-06T23:46:28Z
updated: 2026-12-07T00:04:48Z
transitions:
  - to: ready
    at: 2026-12-06T23:46:35Z
    by: alex
  - to: in-progress
    at: 2026-12-06T23:46:40Z
    by: agent-S-0041
  - to: review
    at: 2026-12-07T00:04:23Z
    by: agent-S-0041
  - to: done
    at: 2026-12-07T00:04:48Z
    by: alex
tags: [server]
touches: [server/internal/api/locks.go, server/internal/api/locks_test.go, design/issues/I-0030-acquirerestartlock-returns-nil-instead-of-context-canceled-for-a-cancelled.md, design/issues/summary.md, design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1067
  priced_by: harness
  turns:
    - day: 2026-12-06
      hand_edits: 1
      work: 18
    - day: 2026-12-07
      ceremony: 1
      work: 13
  models:
    - model: claude-sonnet-5-5
      input: 84
      output: 23201
      cache_read: 4999152
      cache_write: 152672
      cost: 1.3305
  strategic:
    - kind: orchestrator
      seconds: 8
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 8
          output: 55
          cache_read: 174947
          cache_write: 45738
          cost: 0.1448
cost_of_delay:
  inputs:
    time_lost_per_cycle: 15m
    by: flai
    at: 2026-12-06T23:46:28Z
forecast:
  duration: 30m
  delivery: 2026-12-07T01:00:00Z
  basis: a one-line change on three eofCh paths, a test that forces both channels ready, and the close-out
  by: alex
  at: 2026-12-06T23:46:34Z
finalized:
  by: alex
  at: 2026-12-06T23:46:35Z
---
# S-0041 AcquireRestartLock returns nil instead of context.Canceled for a cancelled queued waiter, because its eofCh case races ctx.Done

## Goal

This story remediates [I-0030](../../../design/issues/I-0030-acquirerestartlock-returns-nil-instead-of-context-canceled-for-a-cancelled.md), "AcquireRestartLock returns nil instead of context.Canceled for a cancelled queued waiter, because its eofCh case races ctx.Done". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0030 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0030 is closed with `flai issue close I-0030 --reason` saying what fixed it

## Tasks
- T-0147 Return ctx.Err() on AcquireRestartLock's eofCh paths, with a test that has the stream cancelled and Recv failed before the handler selects
- T-0148 Close I-0030 with what fixed it

## Notes

Cost of delay inputs set by flai from I-0030. time_lost_per_cycle 15m: 15m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T23:46:27Z, 0 days before this story; under one cycle counts as one).
