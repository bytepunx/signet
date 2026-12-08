---
id: S-0056
type: story
nature: remediation
title: The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume
status: done
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T03:12:49Z
transitions:
  - to: ready
    at: 2026-12-08T02:45:29Z
    by: alex
  - to: in-progress
    at: 2026-12-08T02:46:25Z
    by: agent-S-0056
  - to: review
    at: 2026-12-08T02:56:12Z
    by: agent-S-0056
  - to: done
    at: 2026-12-08T03:12:49Z
    by: alex
tags: []
topics: [testing, scripts, docker]
touches: [scripts/test-client-rust.sh, scripts/test-client-rust-mounts.sh, scripts/README.md, docs/contributors/index.md, design/system/release.md, design/issues/I-0023-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 629
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 1
      hand_edits: 1
      work: 30
  models:
    - model: claude-sonnet-5-5
      input: 94
      output: 28310
      cache_read: 5730424
      cache_write: 176489
      cost: 1.5265
  strategic:
    - kind: planner
      seconds: 4
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 9
          output: 2127
          cache_read: 425170
          cache_write: 17293
          cost: 0.1489
    - kind: orchestrator
      seconds: 18
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 12
          output: 109
          cache_read: 312237
          cache_write: 73197
          cost: 0.2469
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: flai
    at: 2026-12-07T23:52:34Z
  value: 12.5
  by: planner-S-0056
  at: 2026-12-07T23:54:49Z
forecast:
  duration: 24m
  delivery: 2026-12-08T03:19:00Z
  basis: "Its own forecast of 24m; 1st in the pull order with an in-progress limit of 4, behind S-0054, S-0055 and S-0057."
  by: flai
  at: 2026-12-08T02:46:17Z
finalized:
  by: alex
  at: 2026-12-08T02:45:27Z
---
# S-0056 The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume

## Goal

This story remediates [I-0023](../../../design/issues/I-0023-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md), "The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0023 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0023 is closed with `flai issue close I-0023 --reason` saying what fixed it

## Tasks
- T-0201 Build the Rust test tier into a target directory per checkout, with a test that fails on a shared one
- T-0205 Reproduce I-0023 with real cargo from two checkouts, then close the issue

## Notes

Cost of delay inputs set by flai from I-0023. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T22:33:20Z, 1.1 days before this story; under one cycle counts as one).

### Planning

**Proposed solution.** Each checkout builds into its own directory of the one volume: `CARGO_TARGET_DIR=/target/<key>`, where the key comes from the checkout's absolute path. The registry volume `signet-client-rust-cargo` stays shared.

| Option | Verdict |
|--------|---------|
| A directory per checkout in `signet-client-rust-target` | Proposed. No checkout reads another's build, and one volume is still all there is to remove |
| A volume per checkout | Same isolation, but volumes of removed worktrees pile up under many names |
| Touch the sources before `cargo test` | Rejected. Every worktree is mounted at `/app`, so a run in another worktree can still overwrite a test binary between its build and its start |

The cost of the proposal: a new worktree pays one cold build of the dependencies, and directories of removed worktrees stay in the volume until it is removed. The concurrent-run argument rests on how cargo names binaries; nobody has observed it here.

**Touches.** `flai touches suggest` refused a story with no touches, so it was run from the paths below.

| Touch | From |
|-------|------|
| `scripts/test-client-rust.sh` | design: I-0023 names it |
| `scripts/test-client-rust-mounts.sh` | layout: the script's test, changed with it by S-0042 |
| `scripts/README.md` | layout: its rows for the two scripts |
| `docs/contributors/index.md` | layout: where a contributor learns what the volume holds and how to clear it |
| `design/system/release.md` | co-change and design: "Tests before review" |
| `design/issues/I-0023-…` and `design/issues/summary.md` | layout: `flai issue close` writes them |

Left out of what co-change listed: `scripts/test.sh`, `system-flow.yaml`, and the workflows already run both scripts and need no change. Nothing under `client-rust/` is touched: its README stays true, and a change there would release the client.

**Forecast.** 24m stands. The two files under `design/issues` that flai writes inflate the size, and cold cargo builds in the reproduction and the close-out offset that.

**Cost of delay.** 12.50 USD a week stands: 5m lost per cycle at 150 USD an hour. It counts only the lost time, not the risk of a close-out passing a branch it did not test, for which there is no input.

**After.** None. The story reads no other story's output.
