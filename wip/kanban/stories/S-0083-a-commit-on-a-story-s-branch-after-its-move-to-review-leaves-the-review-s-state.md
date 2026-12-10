---
id: S-0083
type: story
nature: remediation
title: A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused
status: backlog
owner: alex
created: 2026-12-10T20:36:42Z
updated: 2026-12-10T20:40:42Z
transitions: []
tags: []
topics: [flai, issues, kluster, git]
touches: [design/conventions/work-management.md, docs/operators/kluster.md, design/issues/I-0055-a-commit-on-a-story-s-branch-after-its-move-to-review-leaves-the-review-s-state.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-12-10T20:36:42Z
  value: 25
  by: planner-S-0083
  at: 2026-12-10T20:40:24Z
forecast:
  duration: 7m
  delivery: 2026-12-10T22:22:00Z
  basis: "Its own forecast of 7m; 1st in the pull order with an in-progress limit of 4, with nothing ahead of it."
  by: flai
  at: 2026-12-10T20:40:29Z
finalized:
  by: alex
  at: 2026-12-10T20:40:42Z
---
# S-0083 A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused

## Goal

This story remediates [I-0055](../../../design/issues/I-0055-a-commit-on-a-story-s-branch-after-its-move-to-review-leaves-the-review-s-state.md), "A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0055 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0055 is closed with `flai issue close I-0055 --reason` saying what fixed it

## Tasks
- T-0309 Confirm from the records that a review's state job outlives a moved head, and what ends it
- T-0311 Add the project rule to commit nothing after the move to review, and the runbook that ends a waiting job
- T-0312 Close I-0055, naming the rule and what stays flai's

## Notes

Cost of delay inputs set by flai from I-0055. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-09T01:27:15Z, 1.8 days before this story; under one cycle counts as one).

### Planning

Written by `planner-S-0083`.

What I found:

- The defect is in flai, whose code is in the system-flow repository. I-0055's one instance, S-0069 on 2026-12-09, shows it: the agent committed an issue record after the move to review, the review's state job went on waiting for a deploy at the old head, `flai stream sync` was refused, and the job ended only when the story went back to in-progress.
- TH-0114 shows a second case that I-0055 does not record: alex sent S-0079 back by hand to end a review-entry job waiting for a deploy at a head the branch no longer had.
- D-0070 holds the lesson, but no rule in `design/conventions/work-management.md` states it.
- I did not reproduce the defect, and did not check whether flai 1.115.54 still has it. T-0309 does.

Proposed solution, since I-0055 recommends none, put to the operator on TH-0119:

- In signet, as D-0063 does for a flai defect: a project rule to commit nothing after the move to review, and a runbook in `docs/operators/kluster.md` that ends a job left waiting. Then close I-0055 naming what stays flai's. Criterion 1 then holds only where the rule keeps the case from arising.
- In system-flow, for the operator to record: a state job takes the deploy at a later head, or ends when the head moves.
- Not proposed: a hook that refuses the commit. It would change `.claude/settings.json` or the git config, and it is not known to catch a commit flai makes.

Touches:

| Touch | From |
|-------|------|
| `design/conventions/work-management.md` | design: it holds the project rules for commits, close-out, and review, and D-0070 names it |
| `docs/operators/kluster.md` | design: it holds the operator's account of review deploys and their failures |
| `design/issues/I-0055-a-commit-on-a-story-s-branch-after-its-move-to-review-leaves-the-review-s-state.md` | design: the goal and criterion 2 name it |
| `design/issues/summary.md` | co-change: `flai touches suggest` lists it, and `flai issue close` regenerates it |

None was declared before. `flai touches suggest` needs a path when a story declares none, so I gave it the first three. I left out the rest it listed, such as `scripts/README.md`, `system-flow.yaml`, and `.claude/settings.json`: the plan adds no script, tier, or hook. No folder touch is kept.

Figures:

- Forecast 7m, delivery 2026-12-10T22:21:00Z: `flai forecast` with the four touches, not adjusted. The work is reading two records, two short documents, and an issue close.
- Cost of delay 25.00 USD a week: `flai cod` on the 10m input at 150 USD an hour. Not adjusted: the input counts one occurrence, and counting S-0079's is the operator's call (TH-0119).

No `after`: the story reads no other story's output.
