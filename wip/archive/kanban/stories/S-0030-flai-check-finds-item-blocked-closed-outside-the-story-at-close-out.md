---
id: S-0030
type: story
nature: improvement
title: "flai check finds `item.blocked-closed` outside the story at close-out"
status: done
owner: alex
created: 2026-11-05T22:45:47Z
updated: 2026-12-06T23:30:29Z
transitions:
  - to: ready
    at: 2026-12-06T23:06:31Z
    by: alex
  - to: in-progress
    at: 2026-12-06T23:19:53Z
    by: agent-S-0030
  - to: review
    at: 2026-12-06T23:20:37Z
    by: agent-S-0030
  - to: done
    at: 2026-12-06T23:30:29Z
    by: alex
tags: [remediation]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 47
  priced_by: harness
  turns:
    - day: 2026-12-06
      work: 13
  models:
    - model: claude-sonnet-5-5
      input: 30
      output: 6055
      cache_read: 1190115
      cache_write: 94278
      cost: 0.5567
  strategic:
    - kind: planner
      seconds: 171
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 79
          output: 24362
          cache_read: 2345357
          cache_write: 184845
          cost: 1.2774
    - kind: orchestrator
      seconds: 137
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 74
          output: 617
          cache_read: 2008034
          cache_write: 325234
          cost: 1.5571
cost_of_delay:
  value: 2.5
  by: alex
  at: 2026-12-06T23:06:31Z
forecast:
  duration: 10m
  delivery: 2026-12-06T23:40:00Z
  basis: "Its own forecast of 10m; 2nd in the pull order with an in-progress limit of 4, behind S-0022 and S-0040."
  by: flai
  at: 2026-12-06T23:19:48Z
finalized:
  by: alex
  at: 2026-12-06T08:43:09Z
---
# S-0030 flai check finds `item.blocked-closed` outside the story at close-out

## Goal

This story remediates [I-0010](../../../design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md), "flai check finds `item.blocked-closed` outside the story at close-out". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0010 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0010 is closed with `flai issue close I-0010 --reason` saying what fixed it

## Tasks
- T-0139 Confirm I-0010's cause is gone and record the check in the story

## Notes

### Planning

Revisited again on 2026-12-06. The plan stands. TH-0034 settled that the story is kept and needs no cost of delay, and TH-0047 approved the plan.

- Cause: gone. Both blocked intervals of the archived S-0010 story have an `until`. The second is `2026-11-06T07:42:53Z`, from S-0032's fix. I-0010 is `closed` as "fixed by S-0032". `flai check --strict` on main reports no `item.blocked-closed`. Its one error, a `roles.definition` on the orchestrator's role file, is a different finding.
- Test: none fits. The cause was one stale data file, not a defect in this repository.
- Tasks: T-0139 alone, in one layer. Its words, touches, and `after` are unchanged.
- Touches: `design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md`, declared (first taken from layout). The task changes it only if the closure needs repair. `flai touches suggest` also lists, as co-change, I-0009 and `design/issues/summary.md` (3 of 4 commits) and I-0008 (2 of 4). I left them out: this story changes none of them. No folder touches.
- After: none.
- Forecast duration: 10m, kept. flai gives 2m (32 s per unit of size over 5 done improvement stories, size 3). That is too low, because the close-out job alone took 3m53s to 5m5s for S-0024, S-0025, and S-0026 today.
- Forecast delivery: 2026-12-06T23:12:00Z, which is flai's 23:04 plus the extra 8m. It assumes the story moves to ready at once and review has room.
- Cost of delay: none written, as TH-0034 settled. `flai cod` still fails, with no inputs and no epic to work from.
- Promotion: `flai promote --candidates` leaves S-0030 out for "no cost of delay value", so it stays in backlog until the operator moves it to ready.
