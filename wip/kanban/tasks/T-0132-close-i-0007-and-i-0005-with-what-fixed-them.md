---
id: T-0132
type: task
nature: remediation
title: Close I-0007 and I-0005 with what fixed them
status: done
parent: S-0023
owner: alex
created: 2026-12-06T08:31:30Z
updated: 2026-12-06T22:26:15Z
transitions:
  - to: ready
    at: 2026-12-06T22:26:03Z
    by: agent-S-0023
  - to: in-progress
    at: 2026-12-06T22:26:03Z
    by: agent-S-0023
  - to: done
    at: 2026-12-06T22:26:15Z
    by: agent-S-0023
stream: S-0023
tags: [ci]
touches: [design/issues/I-0007-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md, design/issues/I-0005-bsr-rate-limit-fails-stub-generation-in-the-whole-suite-test-tier-when-buf-token-is-not-set.md, design/issues/summary.md]
after: [T-0128, T-0130]
usage:
  source: log
  seconds: 12
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 2087
      cache_read: 397656
      cache_write: 8639
      cost: 0.0928
---
# T-0132 Close I-0007 and I-0005 with what fixed them

## Work

It waits for T-0128, the fix, and for T-0130, the documentation, so that the reasons it writes are true on the branch.

- Close I-0007 with `flai issue close I-0007 --reason "<text>"`: scripts/buf-generate.sh retries the rate limit and serves an unchanged schema, template, and arguments from a cache shared by the worktrees, so a close-out reaches the BSR only after a schema change; the test is scripts/test-buf-generate.sh. Name the commit.
- Close I-0005 the same way, with its own reason, noting that S-0027 was merged into this story.
- Tick the story's three criteria, each only after you verified it, with `flai criteria tick`.

## Done when

- `flai issue list` shows neither I-0007 nor I-0005 open, and `design/issues/summary.md` is regenerated.
- The story's criteria are ticked.

## Notes
