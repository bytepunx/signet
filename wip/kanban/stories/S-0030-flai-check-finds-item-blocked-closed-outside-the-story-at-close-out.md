---
id: S-0030
type: story
nature: improvement
title: "flai check finds `item.blocked-closed` outside the story at close-out"
status: backlog
owner: alex
created: 2026-11-05T22:45:47Z
updated: 2026-12-06T21:40:36Z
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
      seconds: 124
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 63
          output: 17390
          cache_read: 1878282
          cache_write: 121131
          cost: 0.9061
    - kind: orchestrator
      seconds: 71
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 36
          output: 339
          cache_read: 948640
          cache_write: 165409
          cost: 0.7571
forecast:
  duration: 10m
  delivery: 2026-12-06T23:53:00Z
  basis: "One verify-only task: S-0032 fixed more in 419s of agent time; flai's 2m leaves out the close-out. Delivery is flai's queued 00:13 less the 20m taken off the duration, and assumes the story is moved to ready now."
  by: planner-S-0030
  at: 2026-12-06T21:40:36Z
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

Revisited 2026-12-06 after TH-0034 was resolved: keep S-0030 with its one task, T-0139; no cost of delay is needed.

- Cause: already fixed. All three instances of I-0010 name the archived S-0010 story, whose second blocked interval was left open. S-0032 closed it (`until: 2026-11-06T07:42:53Z`), and I-0010 is `closed` with the reason "fixed by S-0032". `flai check --strict` on main showed no `item.blocked-closed` today.
- Test: none fits. The cause was one stale data file, not a defect in this repository.
- Tasks: T-0139 alone, in one layer, unchanged.
- Touches: `design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md`, declared (first taken from layout). The task changes it only if the closure needs repair. `flai touches suggest` also listed, as co-change, I-0008, I-0009, and `design/issues/summary.md`. I left them out: this story changes none of them. No folder touches.
- After: none. S-0032's fix is already on main.
- Forecast: 10m, lowered from 30m. S-0032, which fixed this and another finding, took 419s of agent time. flai's own 2m counts two criteria and one touch, and no close-out.
- Cost of delay: none written, as TH-0034 settled. `flai cod` has no inputs and no epic to work from.
- Promotion: `flai promote --candidates` leaves S-0030 out for "no cost of delay value", so it stays in backlog until the operator moves it to ready.
