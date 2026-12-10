---
id: S-0086
type: story
nature: remediation
title: The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times
status: done
owner: alex
created: 2026-12-10T21:51:06Z
updated: 2026-12-10T23:08:05Z
transitions:
  - to: ready
    at: 2026-12-10T22:06:43Z
    by: alex
  - to: in-progress
    at: 2026-12-10T22:06:48Z
    by: agent-S-0086
  - to: review
    at: 2026-12-10T22:11:21Z
    by: agent-S-0086
  - to: done
    at: 2026-12-10T23:08:05Z
    by: alex
tags: [client-rust]
topics: [client-rust, spiffe, security]
touches: [client-rust/src/expiry.rs, client-rust/README.md, design/issues/I-0061-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 277
  priced_by: harness
  turns:
    - day: 2026-12-10
      work: 19
  models:
    - model: claude-sonnet-5-5
      input: 50
      output: 16008
      cache_read: 2740406
      cache_write: 139621
      cost: 0.977
  strategic:
    - kind: planner
      seconds: 176
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 54
          output: 20425
          cache_read: 1834964
          cache_write: 206518
          cost: 0.107
        - model: claude-sonnet-5-5
          input: 50
          output: 11712
          cache_read: 1871762
          cache_write: 206040
          cost: 0.8176
    - kind: orchestrator
      seconds: 46
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 27
          output: 207
          cache_read: 841638
          cache_write: 124962
          cost: 0.6346
cost_of_delay:
  inputs:
    time_lost_per_cycle: 3m
    by: flai
    at: 2026-12-10T21:51:06Z
  value: 7.5
  by: planner-S-0086
  at: 2026-12-10T21:54:02Z
forecast:
  duration: 8m
  delivery: 2026-12-10T23:29:00Z
  basis: "flai's median of 72 s per unit over 9 done remediation stories, times size 6 (2 criteria, 4 touches); S-0084, a Rust fix of two tasks, took 6m from in-progress to review."
  by: planner-S-0086
  at: 2026-12-10T21:54:02Z
finalized:
  by: alex
  at: 2026-12-10T22:06:40Z
---
# S-0086 The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times

## Goal

This story remediates [I-0061](../../../design/issues/I-0061-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md), "The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0061 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0061 is closed with `flai issue close I-0061 --reason` saying what fixed it

## Tasks
- T-0313 Make ExpiringStream refuse writes and flushes once its end has passed on either clock
- T-0315 Close I-0061 with what fixed it

## Notes

Cost of delay inputs set by flai from I-0061. time_lost_per_cycle 3m: 3m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-10T21:43:50Z, 0 days before this story; under one cycle counts as one).

### Planning

Proposed solution: one end test in `ExpiringStream` that reads, writes, and flushes all ask. The stream has ended once the wall clock reaches the end or tokio's clock reaches the timer's deadline, and it stays ended. A test under tokio's paused clock reproduces the cause: the timer fires while the wall clock is still early. No ADR is needed, since ADR-0009 already says nothing is sent after the end.

Only the Rust client needs this. A read of the other clients' expiry code found no like gap: Go closes the socket when its timer fires, TypeScript latches the connection's end, and C# goes by the wall clock alone. Python and Elixir close the connection at its deadline; only their close calls were traced.

Touches:

| Path | From | Why |
|------|------|-----|
| `client-rust/src/expiry.rs` | design (I-0061) | `ExpiringStream` and its tests |
| `client-rust/README.md` | design | Says how a connection ends: a timer and a wall-clock check |
| `design/issues/I-0061-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md` | design (criterion 2) | `flai issue close` writes it |
| `design/issues/summary.md` | layout | `flai issue close` rewrites it |

`flai touches suggest`, run from these four, listed other files that changed with them in past commits, mostly other issues. None is added: the fix stays inside `ExpiringStream`, whose only user, `client-rust/src/client.rs`, does not change.

Figures:

- Forecast 8m, delivery 2026-12-10T23:29:00Z: `flai forecast` with the four touches, kept. S-0084 took 6m from in-progress to review, so it is not low.
- Cost of delay 7.50 USD a week: `flai cod` from the 3m input at 150 USD an hour, kept. It counts the failed test run only, from one occurrence. It puts no figure on a write sent after a certificate's end, and none is invented here.
