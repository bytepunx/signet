---
id: S-0052
type: story
nature: improvement
title: "flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges"
status: backlog
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-08T02:46:17Z
transitions: []
tags: [kluster, docs]
topics: [kluster, deployment]
touches: [docs/operators/kluster.md, system-flow.yaml, design/issues/I-0016-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md, design/issues/summary.md]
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
      seconds: 7
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 4
          output: 29
          cache_read: 105810
          cache_write: 16074
          cost: 0.0777
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 15m
    by: flai
    at: 2026-12-07T23:52:33Z
  value: 9.38
  by: planner-S-0052
  at: 2026-12-07T23:55:20Z
forecast:
  duration: 12m
  delivery: 2026-12-08T05:56:00Z
  basis: "Its own forecast of 12m; 6th in the pull order with an in-progress limit of 4, behind S-0054, S-0055, S-0057, S-0056, S-0059, S-0060, S-0061 and S-0062."
  by: flai
  at: 2026-12-08T02:46:17Z
---
# S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges

## Goal

This story remediates [I-0016](../../../design/issues/I-0016-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md), "flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0016 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0016 is closed with `flai issue close I-0016 --reason` saying what fixed it

## Tasks
- T-0195 Confirm which kluster: block a story's deploy reads, with a dry-run probe on this branch
- T-0200 Document which kluster: block flai deploys, and how to try a change to it before acceptance
- T-0204 Close I-0016 saying what the project does now and what stays flai's

## Notes

Cost of delay inputs set by flai from I-0016. time_lost_per_cycle 15m carried over from I-0016's Impact section. Its Impact time_lost_per_cycle was taken rather than the 4m derived from its cost and count.

### Planning

Proposed solution, put to the operator on the plan thread: signet documents the limit and a hand procedure, closes I-0016, and leaves the flai change to system-flow. main's block has named build, deploy, and teardown since S-0035, so the first-deploy case cannot recur here. What is left is a change to the block itself on a story branch. flai runs each command in the story's worktree, so a change to a script is already deployed from the branch.

Not verified: whether flai 1.115.15 still reads main's block. flai's help does not say, and a planner cannot deploy. T-0195 settles it.

No test is planned. The behaviour is flai's, and no test in this repository can reproduce it.

Touches:

| Touch | From |
|---|---|
| `docs/operators/kluster.md` | design: it describes the block and the deploy |
| `system-flow.yaml` | layout: it holds the block; T-0195 changes it and reverts |
| `design/issues/I-0016-…`, `design/issues/summary.md` | the second criterion |

No folder touch and no declared touch. `flai touches suggest` listed other issue files and template-wide commits; none is taken.

No `after`: S-0035, whose scripts and block this reads, is done and on main.

Forecast: 12m, not flai's 8m. T-0195 adds a deploy job, a teardown, and two commits. main's last deploy ended about 50s after S-0046 was accepted, so the job is short.

Cost of delay: 9.38 USD a week, not `flai cod`'s 37.50. That figure takes the 15m as lost every week. I-0016 has one occurrence in the four weeks since 2026-11-09, so it is 37.50 USD divided by four. The first-deploy case cannot recur here, so even this may be high. The input is unchanged.
