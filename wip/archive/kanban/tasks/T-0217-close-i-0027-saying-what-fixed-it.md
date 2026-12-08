---
id: T-0217
type: task
nature: improvement
title: Close I-0027 saying what fixed it
status: done
parent: S-0059
owner: alex
created: 2026-12-07T23:56:00Z
updated: 2026-12-08T02:54:43Z
transitions:
  - to: ready
    at: 2026-12-08T02:54:39Z
    by: agent-S-0059
  - to: in-progress
    at: 2026-12-08T02:54:39Z
    by: agent-S-0059
  - to: done
    at: 2026-12-08T02:54:43Z
    by: agent-S-0059
stream: S-0059
tags: [issues]
touches: [design/issues/I-0027-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md, design/issues/summary.md]
after: [T-0216]
usage:
  source: log
  seconds: 4
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 3
      output: 1002
      cache_read: 189842
      cache_write: 6781
      cost: 0.0554
---
# T-0217 Close I-0027 saying what fixed it

## Work

This waits for T-0216: the cause is gone only once the rule is written.

Run `flai issue close I-0027 --reason` in the story's worktree. Say that a story now asks for a kluster deploy only when `scripts/kluster-needed.sh` or an acceptance criterion calls for one, and tears the namespace down when it is done with it. Say too that flai's story pack still asks every story, so the fix rests on this project's rule.

## Done when

- I-0027 is closed with that reason, and `design/issues/summary.md` no longer lists it.
- Both criteria of S-0059 are verified and ticked.

## Notes
