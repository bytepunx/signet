---
id: S-0068
type: story
nature: improvement
title: A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root
status: done
owner: alex
created: 2026-12-09T00:36:52Z
updated: 2026-12-09T09:34:18Z
transitions:
  - to: ready
    at: 2026-12-09T09:28:30Z
    by: alex
  - to: in-progress
    at: 2026-12-09T09:28:33Z
    by: agent-S-0068
  - to: review
    at: 2026-12-09T09:29:49Z
    by: agent-S-0068
  - to: done
    at: 2026-12-09T09:34:18Z
    by: alex
tags: []
topics: [flai, testing, issues]
touches: [design/conventions/tooling.md, design/issues/I-0041-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 79
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 1
      hand_edits: 2
      work: 27
  models:
    - model: claude-sonnet-5-5
      input: 62
      output: 8209
      cache_read: 2783954
      cache_write: 88377
      cost: 0.7141
  strategic:
    - kind: planner
      seconds: 113
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 10
          output: 25
          cache_read: 588386
          cache_write: 12997
          cost: 0.0365
        - model: claude-sonnet-5-5
          input: 216
          output: 17810
          cache_read: 11650535
          cache_write: 415753
          cost: 2.6729
    - kind: orchestrator
      seconds: 38
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 15
          output: 106
          cache_read: 332621
          cache_write: 82977
          cost: 0.2715
cost_of_delay:
  inputs:
    time_lost_per_cycle: 3m
    by: flai
    at: 2026-12-09T00:36:52Z
  value: 7.5
  by: planner-S-0068
  at: 2026-12-09T00:41:14Z
forecast:
  duration: 5m
  delivery: 2026-12-09T10:17:00Z
  basis: "Its own forecast of 5m; 1st in the pull order with an in-progress limit of 4, behind S-0073."
  by: flai
  at: 2026-12-09T09:27:51Z
finalized:
  by: alex
  at: 2026-12-09T09:28:02Z
---
# S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root

## Goal

This story remediates [I-0041](../../../design/issues/I-0041-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md), "A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0041 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0041 is closed with `flai issue close I-0041 --reason` saying what fixed it

## Tasks
- T-0256 Reproduce which root flai test takes from a scratch folder, with fixtures that run nothing real
- T-0259 Write the project rule for where a flai test probe may run
- T-0262 Close I-0041, naming the rule and what stays flai's

## Notes

Cost of delay inputs set by flai from I-0041. time_lost_per_cycle 3m: 3m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-08T02:50:54Z, 0.9 days before this story; under one cycle counts as one).

### Planning

Written by `planner-S-0068`.

What I found:

- The behaviour is flai's, whose code is in the system-flow repository. In `flai/cmd/test.go`, `checkoutRoot` takes git's top level, and looks for the nearest `system-flow.yaml` only outside git. So a manifest in the scratch folder changes nothing. I read the code and ran no probe.
- The installed flai is 1.115.26, commit 0ac1719c8. The local system-flow source shows no later change to that file.
- D-0062 holds the way round it. No convention states it yet.

Proposed solution, since I-0041 recommends none, put to the operator on the plan thread:

- In signet, as D-0063 does for a flai defect: a project rule in `design/conventions/tooling.md`, then close I-0041 naming what stays flai's. The rule keeps the state from arising, so criterion 1 is ticked with its limit, not reworded (D-0066).
- In system-flow, for the operator to record: `flai test` takes, or refuses to pass over, a manifest nearer than git's top level.
- Not proposed: a script that builds the scratch repository and runs the probe. One occurrence of 3m does not pay for a script, its test, and a tier.

No repository test is planned. The behaviour is flai's, and T-0256 is the reproduction.

Touches:

| Touch | From |
|-------|------|
| `design/conventions/tooling.md` | design: it governs how agents use flai, and every role reads it |
| `design/issues/I-0041-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md` | design: the goal and criterion 2 name it |
| `design/issues/summary.md` | layout: `flai issue close` regenerates it |

None was declared before. `flai touches suggest`, given `design/conventions/testing.md` (which does not exist), `design/conventions/delegation.md`, and `scripts/test-tiers.sh`, listed template-wide files and `system-flow.yaml`. None is taken. `scripts/test-tiers.sh` is only the model the rule points to. `docs/contributors/index.md` is left out: no behaviour changes. No folder touch is kept.

Figures:

- Forecast 5m, not `flai forecast`'s 3m. S-0058, S-0061, S-0062, and S-0065 took 171 to 352 s of agent time.
- Delivery 01:12 on 2026-12-09: flai's 01:10 plus those 2m. It does not count a wait for the operator to finalize the draft.
- Cost of delay 7.50 USD a week: `flai cod` on the 3m input at 150 USD an hour. Not adjusted: one occurrence in under one cycle gives no better rate.

No `after`: the story reads no open story's output.

### Delivery

Criterion 1 is ticked with its limit, as D-0063 does for a flai defect: flai still takes git's top level as the root of `flai test`, as T-0256 showed on flai 1.115.32. The cause no longer occurs only while agents follow the rule in `design/conventions/tooling.md`, which keeps a probe out of a folder under a checkout. No repository test was added, because the behaviour is flai's and T-0256 is the reproduction. Taking a scratch folder's own manifest as the root, or refusing to pass over it, is a system-flow change for the operator to record.
