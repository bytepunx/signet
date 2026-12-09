---
id: S-0079
type: story
nature: improvement
title: wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade
status: done
owner: alex
created: 2026-12-09T04:40:01Z
updated: 2026-12-09T18:06:22Z
transitions:
  - to: ready
    at: 2026-12-09T09:28:37Z
    by: alex
  - to: in-progress
    at: 2026-12-09T09:29:53Z
    by: agent-S-0079
  - to: review
    at: 2026-12-09T09:31:35Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T15:14:53Z
    by: flai
  - to: review
    at: 2026-12-09T15:16:01Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T15:20:45Z
    by: flai
  - to: review
    at: 2026-12-09T15:21:11Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T16:05:26Z
    by: flai
  - to: review
    at: 2026-12-09T16:05:57Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T16:35:14Z
    by: flai
  - to: review
    at: 2026-12-09T16:35:37Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T16:36:55Z
    by: flai
  - to: review
    at: 2026-12-09T17:03:01Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T17:05:37Z
    by: flai
  - to: review
    at: 2026-12-09T17:05:58Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T17:19:22Z
    by: flai
  - to: review
    at: 2026-12-09T17:19:52Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T17:23:30Z
    by: flai
  - to: review
    at: 2026-12-09T17:23:55Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T18:01:44Z
    by: alex
  - to: review
    at: 2026-12-09T18:01:53Z
    by: agent-S-0079
  - to: done
    at: 2026-12-09T18:06:22Z
    by: alex
tags: [flai, wait-for-events]
topics: [flai, issues, wait-for-events]
touches: [design/conventions/work-management.md, design/issues/I-0056-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, design/issues/summary.md, design/issues/I-0059-flai-serve-s-kluster-deploy-of-a-story-that-needs-none-fails-at-the-up-step.md, design/issues/I-0060-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1875
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 9
      hand_edits: 3
      work: 75
  models:
    - model: claude-sonnet-5-5
      input: 198
      output: 26270
      cache_read: 10652930
      cache_write: 216110
      cost: 2.1928
  strategic:
    - kind: planner
      seconds: 33
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 34
          output: 5416
          cache_read: 1828580
          cache_write: 46331
          cost: 0.4365
    - kind: orchestrator
      seconds: 127
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 98
          output: 780
          cache_read: 2527945
          cache_write: 559568
          cost: 2.0373
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: orchestrator
    at: 2026-12-09T04:42:31Z
  value: 25
  by: planner-S-0079
  at: 2026-12-09T04:42:43Z
forecast:
  duration: 5m
  delivery: 2026-12-09T10:17:00Z
  basis: "Its own forecast of 5m; 3rd in the pull order with an in-progress limit of 4, behind S-0073, S-0068 and S-0070."
  by: flai
  at: 2026-12-09T09:27:51Z
finalized:
  by: alex
  at: 2026-12-09T09:28:08Z
---
# S-0079 wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade

## Goal

This story remediates [I-0056](../../../design/issues/I-0056-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md), "wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0056 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0056 is closed with `flai issue close I-0056 --reason` saying what fixed it

## Tasks
- T-0278 Find from S-0074's record what ended the agent while its jobs were held, and which replies keep it waiting
- T-0281 Add the project rule: settle what awaits another story before holding for a job a flai serve upgrade holds
- T-0286 Close I-0056, naming the rule and what stays flai's

## Notes

### Limit of criterion 1

As D-0063 settles for a flai defect signet cannot fix: flai still ends the agent in the same case. `wait_for_events` does not count a pending close-out or deploy job as a reason to wait, and a settled reply of the other story's agent is not shown to start an ended agent again. The project rule in `design/conventions/work-management.md` keeps the case from arising where it can (reply `settled` on each conversation awaiting the other story before the wait) and says what to write when it does (the narrative state naming each pending job). That a settled reply keeps the agent waiting is read from the tool's description and ADR-0154, not shown by a held run, which only a `flai serve` upgrade causes. The flai change is the operator's to record in system-flow. T-0278's Notes hold the reading of the record.

### Planning

Written by `planner-S-0079`.

What I found:

- The defect is in flai, whose code is in the system-flow repository. `wait_for_events` answers `end: true` for a story's agent when a conversation awaits the other story and no task is in progress. A pending close-out or deploy job is not among its conditions, and a settled reply from the other agent does not start an ended agent again.
- I-0056's one instance, S-0074 on 2026-12-09, shows it: `verify` and `kluster_deploy` answered held while `flai serve` upgraded to 1.115.28, MS-0036 and MS-0040 awaited S-0072, and the session ended with both jobs pending. The installed flai is 1.115.32.
- A held answer comes only during an upgrade, which a story's agent cannot cause, so no test here can reproduce it. T-0278 reproduces it from the record (D-0045). I did not run a held request.

Proposed solution, since I-0056 recommends none, put to the operator on TH-0099:

- In signet, as D-0063 does for a flai defect: a project rule in `design/conventions/work-management.md` that has the agent settle each conversation awaiting the other story before it holds for a held job, and write its narrative state when it is ended with a job pending. Then close I-0056 naming what stays flai's. Criterion 1 then holds only where the rule keeps the case from arising.
- In system-flow, for the operator to record: count a pending close-out or deploy job as a reason to wait in `wait_for_events`, and start an ended agent again on a settled reply.

Touches:

| Touch | From |
|-------|------|
| `design/conventions/work-management.md` | design: it holds the project rules for pulling, close-out, and `wait_for_events` |
| `design/issues/I-0056-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md` | design: the goal and criterion 2 name it |
| `design/issues/summary.md` | layout: `flai issue close` regenerates it |

None was declared before. `flai touches suggest` listed nothing for want of a path, so I gave it none and took the three above from the design and the layout. No folder touch is kept.

Figures:

- Forecast 5m, not `flai forecast`'s 3m. Its size counts criteria and touches, not the reading of the record. Delivery 06:48 on 2026-12-09: flai's 06:46 plus that 2m.
- Cost of delay 25.00 USD a week: `flai cod` on the 10m input at 150 USD an hour. The orchestrator set the input on 2026-12-09, as TH-0099 recommended. Not adjusted: one occurrence gives no better rate.

No `after`: the story reads no other story's output.
- 2026-12-09T15:14:53Z: moved to in-progress: flai serve's kluster deploy of S-0079 failed at the up step, at commit 266b9cdb0b22
- 2026-12-09T15:20:45Z: moved to in-progress: rebase and resolve job S-0079-20261209T152045Z: the rebase of story/S-0079 onto main stopped on conflicts in design/issues/summary.md, wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, which flai aborted, so the branch is as it was; its agent settles it in the worktree and syncs it with flai stream sync S-0079
- 2026-12-09T16:05:26Z: moved to in-progress: rebase and resolve job S-0079-20261209T160525Z: the rebase of story/S-0079 onto main stopped on conflicts in design/issues/summary.md, wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, which flai aborted, so the branch is as it was; its agent settles it in the worktree and syncs it with flai stream sync S-0079
- 2026-12-09T16:35:14Z: moved to in-progress: the rebase of story/S-0079 onto main stopped on conflicts in wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, which the acceptance of S-0079 by alex cannot settle, so it aborted the rebase; its agent settles it in the worktree and syncs it with flai stream sync S-0079
- 2026-12-09T16:36:55Z: moved to in-progress: the rebase of story/S-0079 onto main stopped on conflicts in wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, which the acceptance of S-0079 by alex cannot settle, so it aborted the rebase; its agent settles it in the worktree and syncs it with flai stream sync S-0079
- 2026-12-09T17:05:37Z: moved to in-progress: the rebase of story/S-0079 onto main stopped on conflicts in wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, which the acceptance of S-0079 by alex cannot settle, so it aborted the rebase; its agent settles it in the worktree and syncs it with flai stream sync S-0079
- 2026-12-09T17:19:22Z: moved to in-progress: the rebase of story/S-0079 onto main stopped on conflicts in wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, which the acceptance of S-0079 by alex cannot settle, so it aborted the rebase; its agent settles it in the worktree and syncs it with flai stream sync S-0079
- 2026-12-09T17:23:30Z: moved to in-progress: the rebase of story/S-0079 onto main stopped on conflicts in wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, which the acceptance of S-0079 by alex cannot settle, so it aborted the rebase; its agent settles it in the worktree and syncs it with flai stream sync S-0079
- 2026-12-09T18:01:44Z: moved to in-progress: flai serve's review-entry job S-0079-20261209T172404Z waits for a deploy at 90fea69, a head the branch no longer has, while the pending upgrade holds that deploy; sent back only to end that job, nothing to change: move it to review again at 77498de
