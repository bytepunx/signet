---
id: S-0060
type: story
nature: improvement
title: "flai check finds `roles.definition` outside the story at close-out"
status: done
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T03:15:03Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:02Z
    by: alex
  - to: in-progress
    at: 2026-12-08T02:51:36Z
    by: agent-S-0060
  - to: review
    at: 2026-12-08T02:53:58Z
    by: agent-S-0060
  - to: done
    at: 2026-12-08T03:15:03Z
    by: alex
tags: []
topics: [roles, orchestration]
touches: [design/issues/I-0029-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/summary.md, wip/kanban/stories/S-0060-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/I-0042-flai-guard-refuses-a-task-sub-agent-read-only-git-commands-such-as-for-each-ref.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 145
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 1
      hand_edits: 1
      work: 25
  models:
    - model: claude-sonnet-5-5
      input: 70
      output: 13944
      cache_read: 3467446
      cache_write: 126439
      cost: 0.9687
  strategic:
    - kind: orchestrator
      seconds: 19
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 11
          output: 110
          cache_read: 318932
          cache_write: 69950
          cost: 0.2488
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
  delivery: 2026-12-08T04:36:00Z
  basis: "Its own forecast of 7m; 2nd in the pull order with an in-progress limit of 4, behind S-0054, S-0055, S-0056, S-0057 and S-0059."
  by: flai
  at: 2026-12-08T02:49:31Z
finalized:
  by: alex
  at: 2026-12-08T02:45:42Z
---
# S-0060 flai check finds `roles.definition` outside the story at close-out

## Goal

This story remediates [I-0029](../../../design/issues/I-0029-flai-check-finds-roles-definition-outside-the-story-at-close-out.md), "flai check finds `roles.definition` outside the story at close-out". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0029 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0029 is closed with `flai issue close I-0029 --reason` saying what fixed it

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

### Evidence

Observed on 2026-12-08 with flai 1.115.16. The planner's finding holds.

**The grant is in place.** The `orchestration.permissions.accept_reviews` rule of `design/workflows/roles/orchestrator.md` has `tools: [queue_add, verify]`. So does the file on every open story branch: S-0054, S-0055, S-0056, S-0057, S-0059, and S-0060.

**Reproduced once,** in a copy under `bin/S-0060/`, since deleted:

| `verify` in the rule | `flai check` |
|---|---|
| present, as on `main` | 0 errors, 3 warnings, all `wip.overlap` between other stories |
| removed | 1 error, quoted below, and the same 3 warnings |
| restored | 0 errors, 3 warnings |

```text
design/workflows/roles/orchestrator.md:9: error: roles.definition: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it
```

**The recording run predates the fix.**

| Time (UTC, 2026-12-06) | What happened |
|---|---|
| 23:06:23 | `e2acf2b`, "fix: [S-0025] grant verify to the orchestrator role under accept_reviews", committed on S-0025's branch |
| 23:10:43 | S-0024's verify run started on base `528fb2a`, which does not contain `e2acf2b`. Its notes hold the finding, and it passed |
| 23:14:23 | `97ce522` accepted S-0025, bringing the fix to `main` |
| 23:16:10 | The run ended, 5m27.5s after it started. This is I-0029's `first_reported` |

The record is `.flai-cache/verify/S-0024/86d41ed40f2db69c8bf9ef13fb95e54cdd00259b.json` in the main checkout. That the run wrote I-0029 as it ended, finding I-0014 closed by then, is inferred from these times.
