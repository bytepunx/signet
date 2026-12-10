---
id: T-0315
type: task
nature: remediation
title: Close I-0061 with what fixed it
status: done
parent: S-0086
owner: alex
created: 2026-12-10T21:53:51Z
updated: 2026-12-10T22:10:47Z
transitions:
  - to: ready
    at: 2026-12-10T22:10:45Z
    by: agent-S-0086
  - to: in-progress
    at: 2026-12-10T22:10:45Z
    by: agent-S-0086
  - to: done
    at: 2026-12-10T22:10:47Z
    by: agent-S-0086
stream: S-0086
tags: [client-rust]
touches: [design/issues/I-0061-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md, design/issues/summary.md]
after: [T-0313]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 3
      output: 819
      cache_read: 140169
      cache_write: 7141
      cost: 0.05
---
# T-0315 Close I-0061 with what fixed it

## Work

Waits for T-0313, whose fix and test the reason names.

In the story's worktree, run `flai issue close I-0061 --reason "<what fixed it>" --commit`. The reason names S-0086, says that reads, writes, and flushes now end on whichever of the wall clock and tokio's clock reaches the end first, and names the test that reproduces the cause.

## Done when

- I-0061 is closed with that reason, and `design/issues/summary.md` no longer lists it as open.
- `flai check --strict` is clean for the story.

## Notes
