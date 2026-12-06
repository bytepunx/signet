---
id: S-0030
type: story
nature: improvement
title: "flai check finds `item.blocked-closed` outside the story at close-out"
status: backlog
owner: alex
created: 2026-11-05T22:45:47Z
updated: 2026-12-06T21:39:24Z
transitions: []
tags: [remediation]
touches: [design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md]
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
      seconds: 63
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 41
          output: 9267
          cache_read: 1088140
          cache_write: 59141
          cost: 0.4619
    - kind: orchestrator
      seconds: 16
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 21
          output: 131
          cache_read: 527033
          cache_write: 108385
          cost: 0.4258
forecast:
  duration: 30m
  delivery: 2026-12-07T00:13:00Z
  basis: "Its own forecast of 30m; 7th in the pull order with an in-progress limit of 4, behind S-0033, S-0036, S-0037, S-0039, S-0022, S-0023, S-0024, S-0025, S-0038 and S-0026."
  by: flai
  at: 2026-12-06T21:39:24Z
finalized:
  by: alex
  at: 2026-12-06T08:43:09Z
---
# S-0030 flai check finds `item.blocked-closed` outside the story at close-out

## Goal

This story remediates [I-0010](../../../design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md), "flai check finds `item.blocked-closed` outside the story at close-out". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0010 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0010 is closed with `flai issue close I-0010 --reason` saying what fixed it

## Tasks
- T-0139 Confirm I-0010's cause is gone and record the check in the story

## Notes

### Planning

Planned again 2026-12-06 after the operator finalized the story at 08:43:09Z instead of cancelling it as TH-0034 recommended. The thread named "asked" does not exist (`flai thread show asked` finds nothing); the finalizing is the only answer found. So the story stays and gets one verifying task.

- The cause is already fixed. All three instances of I-0010 name one file: the archived `wip/archive/kanban/stories/S-0010-proto-publish-workflow-bsr-push-from-main-and-label-on-proto-v-tags.md`, whose second blocked interval was left open. S-0032 closed it with `flai unblock S-0010`: it now has `until: 2026-11-06T07:42:53Z`. (The first interval's `until: 2026-10-30T01:55:55Z` is older; an earlier version of this note named it by mistake.) I-0010 is already `closed`, with the reason "fixed by S-0032".
- Tasks: T-0139 alone, in one layer. It confirms the fix with `flai check --strict`, confirms the issue's closure, records the evidence in the narrative, and ticks the criteria. A story cannot reach review without a task.
- Touches: `design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md`, from layout. The task changes it only if I-0010's closure needs repair. `flai touches suggest` listed nothing since the story declared no touches. No folder touches.
- After: none. The story reads no output of another story that it waits for; S-0032's fix is already merged.
- Forecast: 30m, raised from flai's 2m, which counts two criteria and no touches. The close-out job dominates.
- Cost of delay: not written. `flai cod` needs inputs only the operator owns (revenue per week, penalty per week, or time lost per cycle), and none are set. The finding no longer occurs, so I recorded no value rather than invent one.
- A test does not fit: the cause was one stale data file, not a defect in this repository.
- Cancelling S-0030 as already fixed remains the cheaper path; it is the operator's call.
