---
id: S-0030
type: story
nature: improvement
title: "flai check finds `item.blocked-closed` outside the story at close-out"
status: backlog
owner: alex
created: 2026-11-05T22:45:47Z
updated: 2026-12-06T08:43:09Z
transitions: []
tags: []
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
      seconds: 6
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 13
          output: 881
          cache_read: 357947
          cache_write: 18991
          cost: 0.1444
    - kind: orchestrator
      seconds: 2
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 3
          output: 19
          cache_read: 97328
          cache_write: 19576
          cost: 0.078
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

## Notes

### Planning

Planned 2026-12-06. No tasks, touches, forecast, or cost of delay written, because the work is already done.

- All three instances of I-0010 name one file: the archived `wip/archive/kanban/stories/S-0010-proto-publish-workflow-bsr-push-from-main-and-label-on-proto-v-tags.md`, whose blocked interval was left open.
- That file's interval now has `until: 2026-10-30T01:55:55Z`. S-0032 (done 2026-11-06) closed it with `flai unblock S-0010`.
- I-0010 is already `closed`, with the reason "fixed by S-0032: flai unblock S-0010 closed the blocked interval left open on the archived story".
- Both acceptance criteria therefore hold without further work: the finding no longer occurs, and the issue is closed. A test does not fit, since the cause was one stale data file and not a defect in flai.
- Recommendation: cancel S-0030 as already fixed by S-0032. See the plan's thread on S-0030.
