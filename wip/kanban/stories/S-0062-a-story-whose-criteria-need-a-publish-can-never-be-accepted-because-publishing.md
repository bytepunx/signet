---
id: S-0062
type: story
nature: remediation
title: A story whose criteria need a publish can never be accepted, because publishing tags only accepted work
status: ready
owner: alex
created: 2026-12-07T23:52:35Z
updated: 2026-12-08T02:46:09Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:09Z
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
  source: sum
  seconds: 0
  models: []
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
      seconds: 7
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 2
          output: 27
          cache_read: 136197
          cache_write: 17148
          cost: 0.0978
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
  delivery: 2026-12-08T00:55:00Z
  basis: "flai forecast gave 19m from 6 remediation stories at size 7, cut to 12m because only documents and one issue change, so no code is written and no component test tier runs; delivery moved 7m earlier to match."
  by: planner-S-0062
  at: 2026-12-07T23:55:15Z
finalized:
  by: alex
  at: 2026-12-08T02:45:51Z
---
# S-0062 A story whose criteria need a publish can never be accepted, because publishing tags only accepted work

## Goal

This story remediates [I-0034](../../../design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md), "A story whose criteria need a publish can never be accepted, because publishing tags only accepted work". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0034 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0034 is closed with `flai issue close I-0034 --reason` saying what fixed it

## Tasks
- T-0196 Write the rule that no criterion needs a publish, and that its follow-up story stays a draft until the publish is out
- T-0199 Check the rule against the three instances and the open stories, then close I-0034

## Notes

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
