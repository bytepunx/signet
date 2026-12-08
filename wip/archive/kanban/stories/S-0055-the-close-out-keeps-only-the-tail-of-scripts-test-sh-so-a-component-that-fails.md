---
id: S-0055
type: story
nature: improvement
title: The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause
status: done
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-08T03:08:49Z
transitions:
  - to: ready
    at: 2026-12-08T02:45:25Z
    by: alex
  - to: in-progress
    at: 2026-12-08T02:45:43Z
    by: agent-S-0055
  - to: review
    at: 2026-12-08T02:51:32Z
    by: agent-S-0055
  - to: done
    at: 2026-12-08T03:08:49Z
    by: alex
tags: []
topics: [testing, scripts, ci]
touches: [scripts/test-tiers.sh, scripts/README.md, design/system/release.md, docs/contributors/index.md, design/issues/I-0022-the-close-out-keeps-only-the-tail-of-scripts-test-sh-so-a-component-that-fails.md, design/issues/summary.md, design/issues/I-0041-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 356
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 1
      work: 27
  models:
    - model: claude-sonnet-5-5
      input: 92
      output: 23008
      cache_read: 5000665
      cache_write: 169856
      cost: 1.3769
  strategic:
    - kind: planner
      seconds: 6
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 29
          output: 1613
          cache_read: 1717469
          cache_write: 22198
          cost: 0.4289
    - kind: orchestrator
      seconds: 53
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 16
          output: 97
          cache_read: 579736
          cache_write: 100087
          cost: 0.4342
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-12-07T23:52:33Z
  value: 5
  by: planner-S-0055
  at: 2026-12-07T23:55:37Z
forecast:
  duration: 12m
  delivery: 2026-12-08T00:22:00Z
  basis: "flai forecast gave 8m (58 s a unit over 4 improvement stories, size 8); raised to 12m because S-0048, which wrote the tier test, took 16m of agent work against flai's 7m. Delivery adds the 4m to flai's 00:18Z and assumes the draft is finalized and pulled in order."
  by: planner-S-0055
  at: 2026-12-07T23:55:37Z
finalized:
  by: alex
  at: 2026-12-08T02:45:22Z
---
# S-0055 The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause

## Goal

This story remediates [I-0022](../../../design/issues/I-0022-the-close-out-keeps-only-the-tail-of-scripts-test-sh-so-a-component-that-fails.md), "The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0022 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0022 is closed with `flai issue close I-0022 --reason` saying what fixed it

## Tasks
- T-0203 The tier test fails when a failing component's output is lost behind a later one's
- T-0207 The documents say why each test script keeps its own tier
- T-0208 Close I-0022 saying that each test script now has its own tier

## Notes

Cost of delay inputs set by flai from I-0022. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T22:29:06Z, 1.1 days before this story; under one cycle counts as one).

### Planning

Proposed solution: keep what S-0048 did, hold it with a test, and close I-0022.

- At the instance, `system-flow.yaml` declared no `tests`, so the close-out ran `scripts/test.sh` as one tier. flai keeps the last 20 lines of a failing `plain` tier, and those were `client-elixir`'s.
- S-0048, accepted on 2026-12-07, gave each test script its own tier. The run stops at the first tier that fails, so the tail is that script's own. The cause no longer occurs.
- No test yet asserts that a failing script's output reaches the report. T-0203 adds that case to `scripts/test-tiers.sh`.
- Not covered: inside one component, flai still keeps only the last 20 lines, plus `go test`'s failure lines. A long log after a failure can still push it out. That limit is flai's, in the system-flow repository, and is not what I-0022 describes.

Where each touch came from. The story declared none. All are files, so no folder touch is kept.

| Touch | From |
|-------|------|
| `scripts/test-tiers.sh` | layout: the test that holds the tiers |
| `scripts/README.md` | co-change (8 of 23 commits) and layout: the script's row |
| `design/system/release.md` | design: "Tests before review" |
| `docs/contributors/index.md` | design and co-change: "Which tests a change runs" |
| `design/issues/I-0022-the-close-out-keeps-only-the-tail-of-scripts-test-sh-so-a-component-that-fails.md` | goal and criteria |
| `design/issues/summary.md` | criteria: `flai issue close` writes it again |

Left out: `system-flow.yaml`, `scripts/test.sh`, and `scripts/close-out.sh` need no change. `.github/workflows/system-flow-check.yml` already runs the tier test.

After: none. The story builds on S-0048's tiers and tier test, which are on main already.

Forecast: 12m, delivery 2026-12-08T00:22:00Z. `flai forecast` gave 8m. It is raised because S-0048 took 16m of agent work against a flai figure of 7m.

Cost of delay: 5 USD a week, against 25 from `flai cod` (10m a week at 150 USD an hour). The input measures the loss while one tier ran the whole suite. S-0048 ended that, so the loss no longer recurs. What is left is an open issue and a behaviour no test asserts. The 5 is a judgement, not a calculation. The input is unchanged.
