---
id: T-0208
type: task
nature: improvement
title: Close I-0022 saying that each test script now has its own tier
status: done
parent: S-0055
owner: alex
created: 2026-12-07T23:55:09Z
updated: 2026-12-08T02:50:46Z
transitions:
  - to: ready
    at: 2026-12-08T02:50:03Z
    by: agent-S-0055
  - to: in-progress
    at: 2026-12-08T02:50:03Z
    by: agent-S-0055
  - to: done
    at: 2026-12-08T02:50:46Z
    by: agent-S-0055
stream: S-0055
tags: [docs]
touches: [design/issues/I-0022-the-close-out-keeps-only-the-tail-of-scripts-test-sh-so-a-component-that-fails.md, design/issues/summary.md]
after: [T-0203]
usage:
  source: log
  seconds: 43
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 19
      output: 4627
      cache_read: 1005602
      cache_write: 34157
      cost: 0.2769
---
# T-0208 Close I-0022 saying that each test script now has its own tier

## Work

Run `flai issue close I-0022 --reason` in the story's worktree. The reason says that S-0048 gave each test script its own tier, so the close-out runs no tier over `scripts/test.sh` and a failing tier's tail is its own, and that `scripts/test-tiers.sh` now reproduces the loss.

This task waits for T-0203, because the reason cites the case that task adds. It shares no path with the documents task, so the two can run together.

## Done when

- I-0022 has status closed, with that reason.
- `design/issues/summary.md` no longer lists it.

## Notes
