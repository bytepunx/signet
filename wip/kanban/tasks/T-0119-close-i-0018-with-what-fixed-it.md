---
id: T-0119
type: task
nature: remediation
title: Close I-0018 with what fixed it
status: done
parent: S-0036
owner: alex
created: 2026-11-29T13:35:55Z
updated: 2026-12-06T08:59:08Z
transitions:
  - to: ready
    at: 2026-12-06T08:50:34Z
    by: agent-S-0036
  - to: in-progress
    at: 2026-12-06T08:50:34Z
    by: agent-S-0036
  - to: done
    at: 2026-12-06T08:59:08Z
    by: agent-S-0036
stream: S-0036
tags: [server]
touches: [design/issues/I-0018-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md, design/issues/summary.md]
after: [T-0112, T-0115, T-0116, T-0117, T-0118]
usage:
  source: log
  seconds: 514
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 2834
      cache_read: 756167
      cache_write: 32291
      cost: 0.1992
---
# T-0119 Close I-0018 with what fixed it

## Work

In the story's worktree, run `flai issue close I-0018 --reason "<what fixed it>" --commit`. The reason says that signetd ends the stream on a half-close, held or queued, and names the clients that now bound their release for older servers.

Waits for T-0112, T-0115, T-0116, T-0117, and T-0118: the reason states what they did.

## Done when

- I-0018 is closed with that reason, and `design/issues/summary.md` agrees.

## Notes
