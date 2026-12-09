---
id: S-0069
type: story
nature: remediation
title: Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock
status: backlog
owner: alex
created: 2026-12-09T00:36:52Z
updated: 2026-12-09T00:43:03Z
transitions: []
tags: [client-rust]
topics: [restart-lock]
touches: [client-rust/src/restart.rs, client-rust/README.md, client-rust/examples/restart_on_change.rs, design/issues/I-0040-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: orchestrator
      seconds: 103
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 19
          output: 203
          cache_read: 745525
          cache_write: 123039
          cost: 0.562
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: orchestrator
    at: 2026-12-09T00:42:52Z
  value: 12.5
  by: planner-S-0069
  at: 2026-12-09T00:43:03Z
forecast:
  duration: 8m
  delivery: 2026-12-09T00:58:00Z
  basis: "flai's 13m (106 s per unit of size, 10 done remediation stories, size 7) lowered to 8m: S-0057, the sibling fix in the same file with the same kind of test, took 267 s of agent time; delivery is flai's less the same 5m."
  by: planner-S-0069
  at: 2026-12-09T00:40:30Z
---
# S-0069 Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock

## Goal

This story remediates [I-0040](../../../design/issues/I-0040-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md), "Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0040 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0040 is closed with `flai issue close I-0040 --reason` saying what fixed it

## Tasks
- T-0238 End the Rust client's wait_for_restart on cancel while it waits for the restart lock
- T-0239 Close I-0040 with what fixed it

## Notes

### Planning

Planned 2026-12-09. The plan is on TH-0089.

Proposed fix, from the one instance of I-0040: `wait_for_restart` in `client-rust/src/restart.rs` selects on `cancel` around `acquire_lock`, cancel branch first, and returns `RestartError::Cancelled`. A test against the in-process server, with a queued lock request, reproduces the cause. signetd stays unchanged: it drops a queued waiter, and releases a held lock, when the stream ends. It sends nothing before it has read the first request (D-0042). The cause was found by reading and has not been run, so T-0238 sees the test fail first.

| Layer | Task | Waits for |
|-------|------|-----------|
| 1 | T-0238 test, fix, rustdoc, README, example | nothing |
| 2 | T-0239 close I-0040 | T-0238 |

Where each touch came from (none was declared before planning):

| Touch | From |
|-------|------|
| `client-rust/src/restart.rs` | design: I-0040 names it |
| `client-rust/README.md` | co-change: 3 of the 3 commits that changed `restart.rs`; it describes cancel and lists the tests |
| `client-rust/examples/restart_on_change.rs` | layout: its shutdown comment and message speak of a cancel before any change |
| `design/issues/I-0040-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md` | criterion 2 |
| `design/issues/summary.md` | layout: `flai issue close` rewrites it |

- No folder touch.
- `client-rust/examples/echo.rs` is left out: it says `wait_for_restart` can be cancelled, which the fix makes true.
- `client-rust/CHANGELOG.md` is left out: S-0057, the last fix to this file, did not change it.
- No story in `after`: this story reads no other story's output.

Tag `client-rust` and topic `restart-lock`, as S-0057 used.

Forecast: 8m. flai gave 13m from 106 s per unit of size over 10 done remediation stories at size 7. Lowered because S-0057, the sibling fix in the same file with the same kind of test, took 267 s of agent time. Kept above that for the test server's watch change and the example. Delivery is flai's 01:03Z less the same 5m, and holds only if the story is finalized and pulled without delay.

Cost of delay: 12.50 USD a week, as `flai cod` gives it: 5m of time lost per 168h cycle at 150 USD an hour. Not adjusted. The orchestrator set the 5m input on 2026-12-09, the figure TH-0089 recommends.

Not covered: Python's and Elixir's clients take no cancel token for this wait, found by reading. TH-0089 says so. The fix reaches a Rust service only once `signet-client` is published and the service upgrades.
