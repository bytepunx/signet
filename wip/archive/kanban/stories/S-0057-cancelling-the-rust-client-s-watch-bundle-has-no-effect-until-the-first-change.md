---
id: S-0057
type: story
nature: remediation
title: Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream
status: done
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T02:59:07Z
transitions:
  - to: ready
    at: 2026-12-08T02:45:35Z
    by: alex
  - to: in-progress
    at: 2026-12-08T02:45:46Z
    by: agent-S-0057
  - to: review
    at: 2026-12-08T02:50:05Z
    by: agent-S-0057
  - to: done
    at: 2026-12-08T02:59:07Z
    by: alex
tags: [client-rust]
topics: [restart-lock]
touches: [client-rust/src/restart.rs, client-rust/README.md, design/issues/I-0024-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md, design/issues/summary.md, design/issues/I-0040-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 267
  priced_by: harness
  turns:
    - day: 2026-12-08
      work: 21
  models:
    - model: claude-sonnet-5-5
      input: 60
      output: 17186
      cache_read: 2925753
      cache_write: 162003
      cost: 1.0443
  strategic:
    - kind: planner
      seconds: 109
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 396
          output: 23741
          cache_read: 25529518
          cache_write: 258125
          cost: 5.5531
    - kind: orchestrator
      seconds: 48
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 21
          output: 188
          cache_read: 546978
          cache_write: 121524
          cost: 0.4275
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: orchestrator
    at: 2026-12-07T23:57:13Z
  value: 12.5
  by: planner-S-0057
  at: 2026-12-07T23:57:24Z
forecast:
  duration: 15m
  delivery: 2026-12-08T01:27:00Z
  basis: "flai's 12m (114 s per unit of size, 3 done remediation stories, size 6) raised to 15m for a failing run and a passing run of the Rust tier in Docker, each with and without spiffe-workload; 8th in the pull order with an in-progress limit of 4."
  by: planner-S-0057
  at: 2026-12-07T23:57:24Z
finalized:
  by: alex
  at: 2026-12-08T02:45:32Z
---
# S-0057 Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream

## Goal

This story remediates [I-0024](../../../design/issues/I-0024-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md), "Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0024 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0024 is closed with `flai issue close I-0024 --reason` saying what fixed it

## Tasks
- T-0186 Watch cancel while the Rust client opens the bundle watch stream
- T-0189 Close I-0024 and record the uncancellable lock wait in wait_for_restart

## Notes

### Planning

Planned 2026-12-07.

Proposed fix, from the one instance of I-0024: `watch_loop` in `client-rust/src/restart.rs` selects on `cancel` around `open()`, as it already does around `recv()` and the backoff sleep. A test against a silent in-process server reproduces the cause. signetd stays unchanged (D-0042, TH-0048). The cause was found by reading and has not been run, so T-0186 sees the test fail first.

| Layer | Task | Waits for |
|-------|------|-----------|
| 1 | T-0186 fix, tests, and README | nothing |
| 2 | T-0189 close I-0024 and record the lock wait | T-0186 |

Where each touch came from (none was declared before planning):

| Touch | From |
|-------|------|
| `client-rust/src/restart.rs` | design: I-0024 names it |
| `client-rust/README.md` | co-change: 2 of the 2 commits that changed `restart.rs`; it lists the tests |
| `design/issues/I-0024-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md` | criterion 2 |
| `design/issues/summary.md` | layout: `flai issue close` rewrites it |

- No folder touch.
- `client-rust/Cargo.toml` and `client-rust/src/client.rs` are left out: they show in co-change, but the in-process test server of S-0038 already builds, and the fix does not reach them.
- No story in `after`: this story reads no other story's output.

Tag `client-rust` and topic `restart-lock`, as S-0038 used.

Forecast: 15m. flai gave 12m from 114 s per unit of size over 3 done remediation stories at size 6. Raised for a failing run and a passing run of the Rust tier in Docker.

Cost of delay: 12.50 USD a week, as `flai cod` gives it: 5m of time lost per 168h cycle at 150 USD an hour. Not adjusted. The orchestrator set the 5m input on 2026-12-07, the figure TH-0071 recommends.

Not covered: the other five clients were not checked for the same cause. The fix reaches a Rust service only once `signet-client` is published and the service upgrades.
