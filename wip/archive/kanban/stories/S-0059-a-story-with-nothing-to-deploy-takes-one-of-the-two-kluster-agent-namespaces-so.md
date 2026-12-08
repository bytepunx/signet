---
id: S-0059
type: story
nature: improvement
title: A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one
status: done
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T03:15:11Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:00Z
    by: alex
  - to: in-progress
    at: 2026-12-08T02:50:25Z
    by: agent-S-0059
  - to: review
    at: 2026-12-08T02:55:08Z
    by: agent-S-0059
  - to: done
    at: 2026-12-08T03:15:11Z
    by: alex
tags: []
topics: [kluster, deployment, testing, scripts]
touches: [scripts/kluster-needed.sh, scripts/test-kluster-needed.sh, scripts/test.sh, system-flow.yaml, scripts/README.md, design/conventions/work-management.md, docs/operators/kluster.md, design/issues/I-0027-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 295
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 3
      hand_edits: 1
      work: 29
  models:
    - model: claude-sonnet-5-5
      input: 82
      output: 30255
      cache_read: 5733494
      cache_write: 204802
      cost: 1.6721
  strategic:
    - kind: orchestrator
      seconds: 46
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 20
          output: 182
          cache_read: 1289603
          cache_write: 81202
          cost: 0.876
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: orchestrator
    at: 2026-12-07T23:59:21Z
  value: 25
  by: planner-S-0059
  at: 2026-12-07T23:59:31Z
forecast:
  duration: 15m
  delivery: 2026-12-08T03:25:00Z
  basis: "Its own forecast of 15m; 2nd in the pull order with an in-progress limit of 4, behind S-0054, S-0055, S-0057 and S-0056."
  by: flai
  at: 2026-12-08T02:46:17Z
finalized:
  by: alex
  at: 2026-12-08T02:45:40Z
---
# S-0059 A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one

## Goal

This story remediates [I-0027](../../../design/issues/I-0027-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md), "A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0027 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0027 is closed with `flai issue close I-0027 --reason` saying what fixed it

## Tasks
- T-0215 Add a script that says whether a branch changes anything the kluster deploy reads, with its test and tier
- T-0216 Tell a story's agent to ask for a kluster deploy only when the branch or a criterion needs one
- T-0217 Close I-0027 saying what fixed it

## Notes

### Planning

**Proposed solution.** A story's agent asks for a kluster deploy only when its branch changes something the deploy reads, or a criterion needs a running system. A new `scripts/kluster-needed.sh` answers the first question, and its test reproduces I-0027. A rule below the marker of `work-management.md` makes agents follow it. The sentence that asks every story to deploy is in flai's story pack, which this repository cannot change. `flai serve`'s own deploy of a story in review is unchanged: the limit counts the namespaces of stories in progress.

Raising `kluster.agent_namespaces` is not proposed: a story with nothing to deploy would still take a namespace, and the number is the operator's.

**Touches.** None was declared. No folder touch is kept. `flai touches suggest` listed no co-change above 10%, so none was taken from it.

| Touch | Source |
|-------|--------|
| `scripts/kluster-needed.sh` | layout: new, beside the other kluster scripts |
| `scripts/test-kluster-needed.sh` | layout: new, its test, for the first criterion |
| `scripts/test.sh` | layout: runs the kluster script tests |
| `system-flow.yaml` | design: `release.md` says every script of `test.sh` has a tier |
| `scripts/README.md` | layout: lists the scripts |
| `design/conventions/work-management.md` | design: project rules go below its marker |
| `docs/operators/kluster.md` | design: D-0044 names it; it describes the deploys |
| `design/issues/I-0027-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md` | design: the second criterion closes it |
| `design/issues/summary.md` | layout: closing an issue rewrites it |

**After.** None: it reads no other open story's output.

**Forecast.** 15m, adjusted from flai's 11m (58 s per unit, size 11). The test needs a scratch git repository with several cases, and S-0040 and S-0048 took about 16m each for scripts with tests and documents. Delivery moves by the same 4m from flai's 00:54.

**Cost of delay.** 25 USD a week, as `flai cod` gives it and unadjusted: 10m of time lost per weekly cycle at 150 USD an hour. The orchestrator set the input, the figure TH-0080 recommended.
