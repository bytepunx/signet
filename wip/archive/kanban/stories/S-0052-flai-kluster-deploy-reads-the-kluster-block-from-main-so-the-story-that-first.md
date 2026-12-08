---
id: S-0052
type: story
nature: improvement
title: "flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges"
status: done
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-08T05:28:58Z
transitions:
  - to: ready
    at: 2026-12-08T03:51:04Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-08T03:51:09Z
    by: agent-S-0052
  - to: review
    at: 2026-12-08T04:02:15Z
    by: agent-S-0052
  - to: done
    at: 2026-12-08T05:28:58Z
    by: alex
tags: [kluster, docs]
topics: [kluster, deployment]
touches: [docs/operators/kluster.md, design/issues/I-0016-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md, design/issues/summary.md, design/issues/I-0049-a-kluster-teardown-asked-while-the-story-s-deploy-job-runs-is-answered-with-the.md, design/conventions/work-management.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 673
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 2
      hand_edits: 1
      work: 71
  models:
    - model: claude-sonnet-5-5
      input: 156
      output: 35758
      cache_read: 11895150
      cache_write: 202060
      cost: 2.3556
  strategic:
    - kind: orchestrator
      seconds: 103
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 40
          output: 301
          cache_read: 1085166
          cache_write: 182807
          cost: 0.8179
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
  delivery: 2026-12-08T05:43:00Z
  basis: "Its own forecast of 12m; 1st in the pull order with an in-progress limit of 4, with nothing ahead of it."
  by: flai
  at: 2026-12-08T03:46:28Z
finalized:
  by: alex
  at: 2026-12-08T03:47:38Z
---
# S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges

## Goal

This story remediates [I-0016](../../../design/issues/I-0016-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md), "flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0016 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0016 is closed with `flai issue close I-0016 --reason` saying what fixed it

## Tasks
- T-0195 Confirm which kluster: block a story's deploy reads, with a dry-run probe on this branch
- T-0200 Document which kluster: block flai deploys, and how to try a change to it before acceptance
- T-0204 Close I-0016 saying what the project does now and what stays flai's

## Notes

### Delivered

Criterion 1 is ticked with a limit, as D-0063 does for a flai defect signet cannot fix. **flai 1.115.16 still reads main's `kluster:` block.** What keeps the cause from arising here:

- main's block has named build, deploy, and teardown since S-0035, so no story is the first to write `deploy`.
- A new project rule keeps the block naming those three scripts. A branch's change to a script is deployed before acceptance.

A story that does change the block still cannot have flai deploy that change. The operator can try it by hand, as `docs/operators/kluster.md` says. If the criterion must hold without this limit, it needs a flai change in system-flow first: send the story back.

No test reproduces the cause: the behaviour is flai's. The probe showed it: commit aa1ca57 added `--dry-run` to the branch's `deploy`, and the deploy still logged `helm upgrade --install`. Only `deploy` was probed.

The hand procedure ran against fake `docker`, `kubectl`, and `helm`, not against the cluster: no agent may use the cluster's kubeconfig.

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
