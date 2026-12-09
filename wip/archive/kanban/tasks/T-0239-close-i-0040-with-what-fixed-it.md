---
id: T-0239
type: task
nature: remediation
title: Close I-0040 with what fixed it
status: done
parent: S-0069
owner: alex
created: 2026-12-09T00:39:58Z
updated: 2026-12-09T01:18:39Z
transitions:
  - to: ready
    at: 2026-12-09T01:18:30Z
    by: agent-S-0069
  - to: in-progress
    at: 2026-12-09T01:18:30Z
    by: agent-S-0069
  - to: done
    at: 2026-12-09T01:18:39Z
    by: agent-S-0069
stream: S-0069
tags: [client-rust]
touches: [design/issues/I-0040-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md, design/issues/summary.md]
after: [T-0238]
usage:
  source: log
  seconds: 9
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 4
      output: 738
      cache_read: 279172
      cache_write: 4694
      cost: 0.0527
---
# T-0239 Close I-0040 with what fixed it

## Work

Waits for T-0238, because the close reason says what fixed the cause.

- Close the issue in the story's worktree with `flai issue close I-0040 --reason`, naming the select around `acquire_lock` and the test that reproduces the cause.
- The issue says the other five clients were not checked. Say in the reason what planning found by reading, after checking it still holds: Go, C#, and TypeScript pass their cancel to the lock wait, and Python and Elixir take no cancel token.

## Done when

- I-0040 is closed with that reason, and `design/issues/summary.md` shows it.
- `flai check --strict` is clean.

## Notes
