---
id: T-0229
type: task
nature: remediation
title: Close I-0049 naming the rule and what stays flai's
status: done
parent: S-0065
owner: alex
created: 2026-12-08T05:30:52Z
updated: 2026-12-08T05:41:01Z
transitions:
  - to: ready
    at: 2026-12-08T05:40:52Z
    by: agent-S-0065
  - to: in-progress
    at: 2026-12-08T05:40:53Z
    by: agent-S-0065
  - to: done
    at: 2026-12-08T05:41:01Z
    by: agent-S-0065
stream: S-0065
tags: [kluster]
touches: [design/issues/I-0049-a-kluster-teardown-asked-while-the-story-s-deploy-job-runs-is-answered-with-the.md, design/issues/summary.md]
after: [T-0228]
usage:
  source: log
  seconds: 8
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 847
      cache_read: 265493
      cache_write: 10229
      cost: 0.0759
---
# T-0229 Close I-0049 naming the rule and what stays flai's

## Work

This task waits for T-0228, since the reason names the rule it writes.

Close the issue with `flai issue close I-0049 --reason`. The reason names the rule, the installed flai version T-0227 probed, and the change that stays flai's: a teardown asked while the story's deploy or checks job waits or runs is queued behind it, or refused, never answered with that job.

Tick each criterion with `flai criteria tick`. Write the limit of criterion 1 in the story's `## Notes`, as D-0063 does: flai still answers with the other job, and the rule only keeps agents from asking then.

## Done when

- I-0049 is closed and `design/issues/summary.md` no longer lists it as open.
- Both criteria are ticked, and the story's `## Notes` state the limit and that the flai change is the operator's to record in system-flow.

## Notes
