---
id: T-0251
type: task
nature: improvement
title: Close I-0042, naming the rule and what stays flai's
status: done
parent: S-0070
owner: alex
created: 2026-12-09T00:40:48Z
updated: 2026-12-09T09:29:41Z
transitions:
  - to: ready
    at: 2026-12-09T09:29:23Z
    by: agent-S-0070
  - to: in-progress
    at: 2026-12-09T09:29:23Z
    by: agent-S-0070
  - to: done
    at: 2026-12-09T09:29:41Z
    by: agent-S-0070
stream: S-0070
tags: [flai, guard]
touches: [design/issues/I-0042-flai-guard-refuses-a-task-sub-agent-read-only-git-commands-such-as-for-each-ref.md, design/issues/summary.md]
after: [T-0248]
usage:
  source: log
  seconds: 18
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 16
      output: 2163
      cache_read: 781358
      cache_write: 25262
      cost: 0.2008
---
# T-0251 Close I-0042, naming the rule and what stays flai's

## Work

This task waits for T-0248, since the reason names the rule it writes.

Close the issue with `flai issue close I-0042 --reason`. The reason names the rule, the flai version T-0246 probed, and the change that stays flai's: `flai guard` counts `git for-each-ref` and `git check-ignore` among the git commands that read.

Tick each criterion with `flai criteria tick`. Write the limit of criterion 1 in the story's `## Notes`, as D-0063 does: flai still refuses both commands, and the rule only keeps a sub-agent from needing them.

## Done when

- I-0042 is closed and `design/issues/summary.md` no longer lists it as open.
- Both criteria are ticked, and the story's `## Notes` state the limit and that the flai change is the operator's to record in system-flow.

## Notes
