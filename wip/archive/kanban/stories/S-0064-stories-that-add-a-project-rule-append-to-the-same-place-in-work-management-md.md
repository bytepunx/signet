---
id: S-0064
type: story
nature: improvement
title: Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict
status: done
owner: alex
created: 2026-12-08T03:46:28Z
updated: 2026-12-09T00:25:01Z
transitions:
  - to: ready
    at: 2026-12-08T03:51:07Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-08T03:51:14Z
    by: agent-S-0064
  - to: review
    at: 2026-12-09T00:13:12Z
    by: agent-S-0064
  - to: done
    at: 2026-12-09T00:25:01Z
    by: alex
blocked:
  - from: 2026-12-08T03:54:53Z
    until: 2026-12-09T00:10:18Z
    reason: awaiting the operator on TH-0086
tags: []
touches: [".gitattributes", scripts/test-convention-merge.sh, scripts/test.sh, scripts/README.md, system-flow.yaml, ".github/workflows/system-flow-check.yml", design/adrs/README.md, design/system/overview.md, design/conventions/git.md, docs/contributors/index.md, design/issues/I-0044-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md, design/issues/summary.md, design/adrs/0005-the-convention-files-merge-by-union-so-two-stories-project-rules-never-conflict.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 392
  priced_by: harness
  turns:
    - day: 2026-12-08
      hand_edits: 1
      work: 15
    - day: 2026-12-09
      hand_edits: 1
      work: 18
  models:
    - model: claude-sonnet-5-5
      input: 124
      output: 40957
      cache_read: 7456246
      cache_write: 368587
      cost: 2.5541
  strategic:
    - kind: planner
      seconds: 138
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 38
          output: 19152
          cache_read: 1778486
          cache_write: 108103
          cost: 0.8019
    - kind: orchestrator
      seconds: 80
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 37
          output: 288
          cache_read: 1009048
          cache_write: 180453
          cost: 0.771
cost_of_delay:
  inputs:
    time_lost_per_cycle: 3m
    by: flai
    at: 2026-12-08T03:46:28Z
  value: 7.5
  by: planner-S-0064
  at: 2026-12-08T03:49:24Z
forecast:
  duration: 12m
  delivery: 2026-12-08T04:17:00Z
  basis: "flai gave 21m from 2 criteria and 12 touches; lowered to 12m because most touches take a few lines and the like stories S-0059 and S-0061 record about 5m of agent time each, with room for an ADR and an untried union merge."
  by: planner-S-0064
  at: 2026-12-08T03:49:24Z
finalized:
  by: alex
  at: 2026-12-08T03:47:48Z
---
# S-0064 Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict

## Goal

This story remediates [I-0044](../../../design/issues/I-0044-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md), "Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0044 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0044 is closed with `flai issue close I-0044 --reason` saying what fixed it

## Tasks
- T-0222 Reproduce I-0044 in a script test and merge the convention files by union
- T-0223 Run the convention merge test in the suite, its own tier, and the check job
- T-0224 Record that convention files merge by union, and tell agents and contributors what it keeps
- T-0225 Close I-0044 with what fixed it

## Notes

Cost of delay inputs set by flai from I-0044. time_lost_per_cycle 3m: 3m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-08T03:16:46Z, 0 days before this story; under one cycle counts as one).

### Planning

Proposed fix, from the one instance: merge `design/conventions/*.md` by union in `.gitattributes`, as `CHANGELOG.md` already does. S-0059, S-0061, and S-0062 each appended under `## Project additions`, at the end of the file, so any two such appends conflict. S-0061 moved its rules to another convention file, which only moves the place. Union keeps both appends.

Union also keeps both sides when two stories reword one rule, or set `updated` to different dates, with no conflict. T-0222 tests this before T-0224 records it. The planner did not run the merge.

Touches:

| Touch | Source |
|-------|--------|
| `.gitattributes` | design: the proposed fix |
| `scripts/test-convention-merge.sh` | layout: new test for the first criterion |
| `scripts/test.sh`, `system-flow.yaml` | layout: a script test needs its place in the suite and a tier; both also co-change |
| `scripts/README.md`, `.github/workflows/system-flow-check.yml` | layout: where script tests are listed and run in CI |
| `design/adrs/README.md`, `design/system/overview.md` | design: `decisions.md` asks for an ADR and the living design; `overview.md` also co-changes |
| `design/conventions/git.md`, `docs/contributors/index.md` | design: tells agents and contributors; both also co-change |
| the I-0044 file, `design/issues/summary.md` | design: the second criterion |

- `work-management.md` and `continuous-improvement.md` are left out: the fix changes how they merge, not their words.
- The other co-change suggestions are left out: no criterion reaches them.
- No folder touch. `flai adr new --commit` adds the new ADR's file to the touches.
- No `after`: the story reads no other open story's output.

Figures:

- Forecast 12m, below flai's 21m. flai counts 12 touches, most of them a few lines. S-0059 and S-0061, also scripts and convention text, record about 5m of agent time each. The rest is room for the ADR and for union behaving otherwise than expected.
- Delivery 04:17Z is flai's 04:26Z less the same 9m. It assumes the pull order flai saw.
- Cost of delay 7.50 USD a week stands as `flai cod` gave it: 3m a week at 150 USD an hour, from one occurrence.

### Delivered

Criterion 1 is met with a limit. Two appended project rules no longer conflict. Rules that share a first or last line merge with that line kept only once, and nothing reports it. The operator chose to keep union on TH-0086. [ADR-0005](../../../design/adrs/0005-the-convention-files-merge-by-union-so-two-stories-project-rules-never-conflict.md) records the costs.

Accepting a story merges its branch by union too. When `main` has changed one of the story's convention files since its last sync, read the file after accepting.
