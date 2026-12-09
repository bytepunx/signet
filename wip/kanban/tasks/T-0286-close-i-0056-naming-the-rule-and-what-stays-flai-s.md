---
id: T-0286
type: task
nature: improvement
title: Close I-0056, naming the rule and what stays flai's
status: done
parent: S-0079
owner: alex
created: 2026-12-09T04:41:28Z
updated: 2026-12-09T09:31:04Z
transitions:
  - to: ready
    at: 2026-12-09T09:30:50Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T09:30:50Z
    by: agent-S-0079
  - to: done
    at: 2026-12-09T09:31:04Z
    by: agent-S-0079
stream: S-0079
tags: [flai, wait-for-events]
touches: [design/issues/I-0056-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md, design/issues/summary.md]
after: [T-0281]
usage:
  source: log
  seconds: 14
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 12
      output: 1725
      cache_read: 394097
      cache_write: 14768
      cost: 0.1158
---
# T-0286 Close I-0056, naming the rule and what stays flai's

## Work

This task waits for T-0281, since the reason names the rule it writes.

Close the issue with `flai issue close I-0056 --reason`. The reason names the rule, the flai version T-0278 read the record at, and the changes that stay flai's: `wait_for_events` counts a pending close-out or deploy job as a reason to wait, and a settled reply starts an ended agent again.

Tick each criterion with `flai criteria tick`. Write the limit of criterion 1 in the story's `## Notes`, as D-0063 does: flai still ends the agent in the same case, and the rule only keeps the case from arising where it can, and says what to write when it does. The flai change is the operator's to record in system-flow.

## Done when

- I-0056 is closed and `design/issues/summary.md` no longer lists it as open.
- Both criteria are ticked, and the story's `## Notes` state the limit and that the flai change is the operator's to record in system-flow.

## Notes
