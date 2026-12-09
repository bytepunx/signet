---
id: T-0281
type: task
nature: improvement
title: "Add the project rule: settle what awaits another story before holding for a job a flai serve upgrade holds"
status: done
parent: S-0079
owner: alex
created: 2026-12-09T04:41:22Z
updated: 2026-12-09T09:30:34Z
transitions:
  - to: ready
    at: 2026-12-09T09:30:29Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T09:30:29Z
    by: agent-S-0079
  - to: done
    at: 2026-12-09T09:30:34Z
    by: agent-S-0079
stream: S-0079
tags: [flai, wait-for-events]
touches: [design/conventions/work-management.md]
after: [T-0278]
usage:
  source: log
  seconds: 5
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 222
      cache_read: 76366
      cache_write: 2645
      cost: 0.0204
---
# T-0281 Add the project rule: settle what awaits another story before holding for a job a flai serve upgrade holds

## Work

This task waits for T-0278, since the rule says only what that task found the record to show.

Write the rule under `## Project additions` in `design/conventions/work-management.md`, below the last project rule, and bump its `updated` date. Say, for every story's agent:

- `verify` and `kluster_deploy` answer held while `flai serve` upgrades, and the next `wait_for_events` can answer `end: true` with both jobs pending, because a conversation awaits the other story and no task is in progress (I-0056).
- Before the wait that follows a held answer, reply `settled` on each conversation that awaits the other story, so that none keeps `wait_for_events` from waiting for the job's event. Do this when T-0278 found that it keeps the agent waiting.
- When the answer is still `end: true` with a job pending, write the narrative's `## Current state` and `## Next steps` with `stream_state`, naming each pending job and that it is asked for again, and end. Who restarts the agent is as T-0278 found.
- Ask for each held job again once the agent is running again, and read the `verified` or `kluster` event it answers with.
- The rule goes once `wait_for_events` waits while a job is pending.

Name what stays flai's: `wait_for_events` should count a pending close-out or deploy job as a reason to wait, and a settled reply of the other story's agent should start an ended agent again. The operator records that in system-flow.

## Done when

- The rule is under `## Project additions`, and the baseline above the marker is unchanged.
- The rule names the held answer, the settled reply, the narrative text, and what stays flai's.
- `flai test design/conventions/work-management.md` passes.

## Notes
