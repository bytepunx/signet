---
id: S-0062
type: story
nature: remediation
title: A story whose criteria need a publish can never be accepted, because publishing tags only accepted work
status: done
owner: alex
created: 2026-12-07T23:52:35Z
updated: 2026-12-08T05:31:25Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:09Z
    by: alex
  - to: in-progress
    at: 2026-12-08T03:12:58Z
    by: agent-S-0062
  - to: review
    at: 2026-12-08T03:15:44Z
    by: agent-S-0062
  - to: done
    at: 2026-12-08T05:31:25Z
    by: alex
tags: []
topics: [release, planning]
touches: [design/conventions/work-management.md, design/system/release.md, docs/operators/release.md, design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 171
  priced_by: harness
  turns:
    - day: 2026-12-08
      hand_edits: 1
      work: 29
  models:
    - model: claude-sonnet-5-5
      input: 76
      output: 20501
      cache_read: 4414354
      cache_write: 156511
      cost: 1.2536
  strategic:
    - kind: planner
      seconds: 2
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 13
          output: 2469
          cache_read: 776864
          cache_write: 20087
          cost: 0.2456
    - kind: orchestrator
      seconds: 23
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 11
          output: 129
          cache_read: 348872
          cache_write: 90897
          cost: 0.2827
cost_of_delay:
  inputs:
    time_lost_per_cycle: 39m
    by: flai
    at: 2026-12-07T23:52:35Z
  value: 97.5
  by: planner-S-0062
  at: 2026-12-07T23:55:15Z
forecast:
  duration: 12m
  delivery: 2026-12-08T03:31:00Z
  basis: "Its own forecast of 12m; 2nd in the pull order with an in-progress limit of 4, behind S-0061."
  by: flai
  at: 2026-12-08T03:12:49Z
finalized:
  by: alex
  at: 2026-12-08T02:45:51Z
---
# S-0062 A story whose criteria need a publish can never be accepted, because publishing tags only accepted work

## Goal

This story remediates [I-0034](../../../design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md), "A story whose criteria need a publish can never be accepted, because publishing tags only accepted work". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0034 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0034 is closed with `flai issue close I-0034 --reason` saying what fixed it

## Tasks
- T-0196 Write the rule that no criterion needs a publish, and that its follow-up story stays a draft until the publish is out
- T-0199 Check the rule against the three instances and the open stories, then close I-0034

## Notes

### Result

The fix is a written rule in the project additions of `design/conventions/work-management.md`. Nothing enforces it: flai neither warns of such a criterion nor holds `after` until a publish. That would be a system-flow change.

| Instance | What in the rule stops it |
|----------|---------------------------|
| S-0042: criteria 1 and 2 needed the clients on their registries | No criterion needs an artifact on a registry; the planner drafts none; whoever plans or pulls the story asks before work starts |
| S-0044: criterion 2 needed a `client-typescript` release, and TH-0058's advice was never acted on | The agent does not move the story to `review` while the criterion still needs a publish, so the question gets settled first |
| S-0047: made ready before any publish, because `after` cleared at acceptance | The follow-up stays a draft until its workflow runs succeeded and the result is there |

No test reproduces the cause. Both behaviors the issue names, the refusal to accept and `after` clearing at acceptance, are flai's. A check here would have to guess from a criterion's wording, and nothing in this repository runs before a story is made ready. What was checked: the markdown lint passes, and `flai prime` prints the rule for the planner, the orchestrator, and a story's agent.

Open stories read for a criterion that needs a publish, on 2026-12-08: S-0052, S-0053, S-0058, S-0059, S-0060, S-0061, S-0063, and this one. Each has only the two stock criteria, and none of the issues they remediate shows only after a publish of signet. No thread was opened. There is no open epic.

No kluster deploy: the branch changes only documents and one issue, so there is nothing to check in a namespace (I-0027).

Cost of delay inputs set by flai from I-0034. time_lost_per_cycle 39m: 13m per occurrence × 3 occurrences ÷ 1 cycle of 168h (first reported 2026-12-07T04:41:59Z, 0.8 days before this story; under one cycle counts as one).

### Planning

Proposed solution: a rule in this project's own documents, not a script and not a change to flai. A criterion is one the story can meet before acceptance. What only a publish can show goes in a follow-up story that stays a draft until the publish is out. D-0053 holds the first half already. Nothing yet covers the third instance, where `after` cleared at acceptance and not at publish.

No test is planned. Both behaviors the issue names are flai's, and a scan of criteria wording would misfire and has nowhere to run before a story is made ready (compare D-0045).

Touches, none declared before:

| Path | From |
|------|------|
| `design/conventions/work-management.md` | design: the planner, the orchestrator, and story agents all read it |
| `design/system/release.md` | design: the release flow, linked by D-0053's subject |
| `docs/operators/release.md` | design: D-0053's path, and where the operator publishes |
| `design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md` | goal and criterion 2 |
| `design/issues/summary.md` | co-change: regenerated when an issue closes |

Left out of what `flai touches suggest` listed: the scripts and workflows, since no script changes, and `design/conventions/git.md`, which the planner and orchestrator do not read. No folder touch. No `after`: the story reads no other story's output.

Forecast: `flai forecast` gave 19m (6 remediation stories, size 7). Set to 12m: documents and one issue only. S-0047, a remediation of similar shape, took about 8m of agent time. The delivery moves from 01:02Z to 00:55Z to match, and assumes the 12 stories ahead are finalized and pulled.

Cost of delay: 97.50 USD a week, as `flai cod` gives it from flai's input of 39m lost per cycle at 150 USD an hour. Not adjusted.
