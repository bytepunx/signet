---
id: S-0060
type: story
nature: improvement
title: "flai check finds `roles.definition` outside the story at close-out"
status: ready
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T02:46:02Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:02Z
    by: alex
tags: []
topics: [roles, orchestration]
touches: [design/issues/I-0029-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/summary.md, wip/kanban/stories/S-0060-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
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
          input: 3
          output: 33
          cache_read: 143568
          cache_write: 16246
          cost: 0.1019
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1m
    by: orchestrator
    at: 2026-12-07T23:57:13Z
  value: 2.5
  by: planner-S-0060
  at: 2026-12-07T23:57:23Z
forecast:
  duration: 7m
  delivery: 2026-12-08T00:47:00Z
  basis: "flai's 80 s per size unit over 11 done improvement stories, size 5 (2 criteria, 3 touches), kept: S-0046, a small recent improvement, took under 4m, and this one adds only a scratch reproduction."
  by: planner-S-0060
  at: 2026-12-07T23:55:14Z
finalized:
  by: alex
  at: 2026-12-08T02:45:42Z
---
# S-0060 flai check finds `roles.definition` outside the story at close-out

## Goal

This story remediates [I-0029](../../../design/issues/I-0029-flai-check-finds-roles-definition-outside-the-story-at-close-out.md), "flai check finds `roles.definition` outside the story at close-out". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0029 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0029 is closed with `flai issue close I-0029 --reason` saying what fixed it

## Tasks
- T-0198 Confirm I-0029's finding is gone and was recorded from a tree older than its fix
- T-0202 Close I-0029 naming the fix that was already in place

## Notes

### Planning

**Finding.** The cause is already gone. The story verifies and closes; it builds nothing.

- I-0029 has one instance, S-0024's close-out at 2026-12-06T23:16:10Z. Its message is I-0014's: `design/workflows/roles/orchestrator.md` listed `mcp__flai__verify`, which no rule of the role granted.
- S-0025 fixed that by granting `verify` under `accept_reviews`. The fix reached `main` at 23:14:23Z and closed I-0014.
- The run that recorded I-0029 had run its check at 23:10:43Z on base `528fb2a`, before the fix. It wrote the issue when its test tier ended, so flai made a new issue instead of counting on a closed one. The last step is inferred from the verify record and the commit times.
- On `main` at planning time, `flai check` reports 0 errors and 0 warnings.

**Solution proposed** (the issue asks for one): no code change and no repository test, as D-0045 records for a `flai check` finding already fixed. Criterion 1 is met by T-0198's evidence and one reproduction in a scratch copy.

**Touches.** The story declared none, and `flai touches suggest` found no file changed with the issue or the role file often enough.

| Touch | Source |
|---|---|
| `design/issues/I-0029-flai-check-finds-roles-definition-outside-the-story-at-close-out.md` | design: the issue the goal links, which `flai issue close` rewrites |
| `design/issues/summary.md` | layout: `flai issue close` rewrites it |
| `wip/kanban/stories/S-0060-flai-check-finds-roles-definition-outside-the-story-at-close-out.md` | layout: where T-0198 writes its evidence |

`design/workflows/roles/orchestrator.md` is left out, since nothing changes it. No folder touch is kept.

**`after`.** None. S-0025's output is on `main` already.

**Topics.** `roles` and `orchestration`, as S-0025 had, so the pack loads D-0043 and D-0045.

**Forecast.** 7m, flai's own figure, kept.

**Cost of delay.** 2.50 USD a week, flai's figure, kept: 1m lost per weekly cycle at 150 USD an hour. The orchestrator set the input on 2026-12-07, as TH-0072 recommended.

**Tasks.** T-0198 (layer 1), then T-0202 (layer 2), which states what T-0198 observed.
