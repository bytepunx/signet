---
id: S-0065
type: story
nature: remediation
title: A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing
status: done
owner: alex
created: 2026-12-08T05:28:58Z
updated: 2026-12-08T06:16:48Z
transitions:
  - to: ready
    at: 2026-12-08T05:35:38Z
    by: alex
  - to: in-progress
    at: 2026-12-08T05:35:43Z
    by: agent-S-0065
  - to: review
    at: 2026-12-08T05:41:30Z
    by: agent-S-0065
  - to: done
    at: 2026-12-08T06:16:48Z
    by: alex
tags: []
topics: [flai, issues, kluster, deployment]
touches: [docs/operators/kluster.md, design/conventions/work-management.md, design/issues/I-0049-a-kluster-teardown-asked-while-the-story-s-deploy-job-runs-is-answered-with-the.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 352
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 1
      hand_edits: 2
      work: 29
  models:
    - model: claude-sonnet-5-5
      input: 72
      output: 12463
      cache_read: 3908068
      cache_write: 150572
      cost: 1.1179
  strategic:
    - kind: planner
      seconds: 135
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 40
          output: 14809
          cache_read: 1986047
          cache_write: 131515
          cost: 0.8728
    - kind: orchestrator
      seconds: 79
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 49
          output: 457
          cache_read: 1281579
          cache_write: 248394
          cost: 0.9867
cost_of_delay:
  inputs:
    time_lost_per_cycle: 3m
    by: flai
    at: 2026-12-08T05:28:58Z
  value: 7.5
  by: planner-S-0065
  at: 2026-12-08T05:31:05Z
forecast:
  duration: 12m
  delivery: 2026-12-08T10:35:00Z
  basis: "Its own forecast of 12m; 1st in the pull order with an in-progress limit of 4, behind S-0053 and S-0064."
  by: flai
  at: 2026-12-08T05:35:30Z
finalized:
  by: alex
  at: 2026-12-08T05:35:37Z
---
# S-0065 A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing

## Goal

This story remediates [I-0049](../../../design/issues/I-0049-a-kluster-teardown-asked-while-the-story-s-deploy-job-runs-is-answered-with-the.md), "A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0049 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0049 is closed with `flai issue close I-0049 --reason` saying what fixed it

## Tasks
- T-0227 Probe how the installed flai answers a teardown asked while the story's deploy job runs
- T-0228 Write the rule: ask for a kluster teardown only once the story's other jobs have ended
- T-0229 Close I-0049 naming the rule and what stays flai's

## Notes

Cost of delay inputs set by flai from I-0049. time_lost_per_cycle 3m: 3m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-08T03:56:26Z, 0.1 days before this story; under one cycle counts as one).

### Planning

Written by `planner-S-0065`.

What I found:

- The defect is in flai, whose code is in the system-flow repository. The installed flai 1.115.17 is built from commit 5ce0bdda2.
- In system-flow's source, `flai/internal/serve/kluster_requests.go` answers a teardown request with any job of the story that is running, and with a waiting job of another kind. So a deploy or a checks job swallows it, waiting or running. I read the code and ran no deploy.
- The `kluster_teardown` tool's description says `started` false means a teardown job was already queued or running. That is not what the code does.

Proposed solution, since I-0049 recommends none, put to the operator on the plan thread:

- In signet, as D-0063 does for a flai defect: a project rule and a line in the operator guide, then close I-0049 naming what stays flai's. Criterion 1 then holds only while agents follow the rule.
- In system-flow, for the operator to record: a teardown asked while another job of the story waits or runs is queued behind it, or refused.

No repository test is planned. The behaviour is flai's, and T-0227's probe is the reproduction.

Touches:

| Touch | From |
|-------|------|
| `docs/operators/kluster.md` | design: it says when a story deploys and tears down |
| `design/conventions/work-management.md` | design: it holds the project's teardown rule |
| `design/issues/I-0049-a-kluster-teardown-asked-while-the-story-s-deploy-job-runs-is-answered-with-the.md` | design: the goal and criterion 2 name it |
| `design/issues/summary.md` | layout: `flai issue close` regenerates it |

None was declared before. `flai touches suggest` listed other issue files, `system-flow.yaml`, and template-wide files. None is taken. No folder touch is kept.

Figures:

- Forecast 12m, not `flai forecast`'s 9m. T-0227 waits on a deploy job and a teardown job.
- Delivery 07:50 on 2026-12-08: flai's 07:47 plus those 3m. It does not count a wait for the operator to finalize the draft or to free the review column.
- Cost of delay 7.50 USD a week: `flai cod` on the 3m input at 150 USD an hour. Not adjusted: one occurrence in under one cycle gives no better rate.

No `after`: the story reads no open story's output. S-0058, S-0062, and S-0064 concern `work-management.md` or its rules, which a trial merge judges.

### Delivery

Written by `agent-S-0065`.

The limit of criterion 1, as D-0063 and TH-0087 have it:

- flai is unchanged. A teardown asked while the story's deploy job runs is still answered with that job and queues nothing (reproduced on 1.115.17, T-0227).
- The cause no longer occurs only while agents follow the project rule: ask once the story's other jobs have ended, and read the answer.
- No repository test was added: the behaviour is flai's. The probe in T-0227 is the reproduction.

Left for the operator to record in system-flow: queue such a teardown behind the story's deploy or checks job, or refuse it, and correct the tool's description of `started` false.
