---
id: T-0114
type: task
nature: remediation
title: Close I-0011 with what fixed it and what it leaves open
status: done
parent: S-0033
owner: alex
created: 2026-11-29T13:35:38Z
updated: 2026-12-06T08:51:20Z
transitions:
  - to: ready
    at: 2026-12-06T08:51:19Z
    by: agent-S-0033
  - to: in-progress
    at: 2026-12-06T08:51:19Z
    by: agent-S-0033
  - to: done
    at: 2026-12-06T08:51:20Z
    by: agent-S-0033
stream: S-0033
tags: [release]
touches: [design/issues/I-0011-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md, design/issues/summary.md]
after: [T-0111, T-0113]
usage:
  source: log
  seconds: 1
  estimated: true
  priced_by: harness
  models: []
---
# T-0114 Close I-0011 with what fixed it and what it leaves open

## Work

Waits for T-0111 and T-0113: the reason states a fix that is in place and documented.

- Run `flai issue close I-0011 --reason "<what fixed it>" --commit` in the story's worktree.
- The reason names the cause found (the publish ran at the head of a stale line whose tree had no release workflow), the check that now refuses it, and what the check does not cover.
- Leave `server/v0.11.1` where it is: the runbook says not to delete a pushed tag.

## Done when

- [ ] I-0011 is closed with a reason naming the fix and its limit
- [ ] `design/issues/summary.md` no longer lists it as open
- [ ] `flai check --strict` passes

## Notes
