---
id: S-0084
type: story
nature: improvement
title: The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock
status: done
owner: alex
created: 2026-12-10T20:36:43Z
updated: 2026-12-10T21:51:06Z
transitions:
  - to: ready
    at: 2026-12-10T21:39:13Z
    by: alex
  - to: in-progress
    at: 2026-12-10T21:39:18Z
    by: agent-S-0084
  - to: review
    at: 2026-12-10T21:45:17Z
    by: agent-S-0084
  - to: done
    at: 2026-12-10T21:51:06Z
    by: alex
tags: [client-rust]
topics: [restart-lock]
touches: [client-rust/src/restart.rs, client-rust/README.md, design/issues/I-0053-the-rust-client-s-wait-for-restart-leaves-its-bundle-watch-running-after-it.md, design/issues/summary.md, design/issues/I-0061-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md, design/issues/I-0062-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 364
  priced_by: harness
  turns:
    - day: 2026-12-10
      ceremony: 1
      work: 24
  models:
    - model: claude-sonnet-5-5
      input: 72
      output: 20918
      cache_read: 4547142
      cache_write: 190587
      cost: 1.3999
  strategic:
    - kind: planner
      seconds: 43
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 31
          output: 8468
          cache_read: 1573258
          cache_write: 52619
          cost: 0.4525
    - kind: orchestrator
      seconds: 87
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 45
          output: 438
          cache_read: 1308352
          cache_write: 216104
          cost: 1.0045
cost_of_delay:
  inputs:
    time_lost_per_cycle: 2m
    by: orchestrator
    at: 2026-12-10T20:40:54Z
  value: 5
  by: planner-S-0084
  at: 2026-12-10T20:41:05Z
forecast:
  duration: 8m
  delivery: 2026-12-10T22:57:00Z
  basis: "Its own forecast of 8m; 1st in the pull order with an in-progress limit of 4, with nothing ahead of it."
  by: flai
  at: 2026-12-10T21:39:06Z
finalized:
  by: alex
  at: 2026-12-10T21:39:12Z
---
# S-0084 The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock

## Goal

This story remediates [I-0053](../../../design/issues/I-0053-the-rust-client-s-wait-for-restart-leaves-its-bundle-watch-running-after-it.md), "The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0053 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0053 is closed with `flai issue close I-0053 --reason` saying what fixed it

## Tasks
- T-0308 Stop the Rust client's bundle watch when wait_for_restart returns
- T-0310 Close I-0053 and record the same leak in the Go, TypeScript, and C# clients

## Notes

### Planning

Planned 2026-12-10. The plan is on TH-0118.

Proposed fix, from the one instance of I-0053: `wait_for_restart_from` in `client-rust/src/restart.rs` gives its watch a child of the caller's token and holds the drop guard, so the watch stops on every return and when the future is dropped. `watch_bundle` and `watch_loop` stay unchanged. The cause was found by reading and has not been run, so T-0308 sees the test fail first.

| Layer | Task | Waits for |
|-------|------|-----------|
| 1 | T-0308 test, fix, rustdoc, README | nothing |
| 2 | T-0310 close I-0053, record the leak in the other clients | T-0308 |

Where each touch came from (none was declared before planning):

| Touch | From |
|-------|------|
| `client-rust/src/restart.rs` | design: I-0053 names it |
| `client-rust/README.md` | layout: its "Coordinated restarts" text says when the watch stops, and it lists the tests |
| `design/issues/I-0053-the-rust-client-s-wait-for-restart-leaves-its-bundle-watch-running-after-it.md` | criterion 2 |
| `design/issues/summary.md` | layout: `flai issue close` and `flai issue new` rewrite it |

- No folder touch. The new issue T-0310 records has no file name yet; closing the task widens the touches to it.
- `client-rust/Cargo.toml` is left out, though `flai touches suggest` lists it: `tokio-util` 0.7 is already a dependency and has the child token and its guard.
- `client-rust/examples/restart_on_change.rs` is left out: its comments speak of cancel, which does not change.
- No story in `after`: this story reads no other story's output.

Tag `client-rust` and topic `restart-lock`, as S-0057 and S-0069 used.

Forecast: 8m. flai gives 3m from 24 s per unit of size over 7 done improvement stories at size 6. Raised because T-0238 of S-0069, the same kind of test and fix in the same file, took 392 s of agent time, and the issue work follows. The delivery date is flai's to move as the pull order changes.

Cost of delay: 5.00 USD a week, as `flai cod` gives it: 2m of time lost per 168h cycle at 150 USD an hour. Not adjusted. The orchestrator set the 2m input on 2026-12-10, the figure TH-0118 recommends.
