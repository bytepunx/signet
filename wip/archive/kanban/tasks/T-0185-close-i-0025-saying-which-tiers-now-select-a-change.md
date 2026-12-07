---
id: T-0185
type: task
nature: improvement
title: Close I-0025 saying which tiers now select a change
status: done
parent: S-0048
owner: alex
created: 2026-12-07T21:31:23Z
updated: 2026-12-07T21:54:29Z
transitions:
  - to: ready
    at: 2026-12-07T21:54:26Z
    by: agent-S-0048
  - to: in-progress
    at: 2026-12-07T21:54:26Z
    by: agent-S-0048
  - to: done
    at: 2026-12-07T21:54:29Z
    by: agent-S-0048
stream: S-0048
tags: [docs]
touches: [design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md, design/issues/summary.md]
after: [T-0183, T-0184]
usage:
  source: log
  seconds: 3
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 3
      output: 937
      cache_read: 171279
      cache_write: 5530
      cost: 0.0449
---
# T-0185 Close I-0025 saying which tiers now select a change

## Work

Waits for T-0183 and T-0184, so that the issue closes on a fix that is tested, run in CI, and documented.

Run `flai issue close I-0025 --reason` in the story's worktree. Say that `system-flow.yaml` now declares a tier per test script, selected by paths, and that `scripts/test-tiers.sh` holds the selection. `flai` writes the reason unlinted (I-0036), so backquote every path in it.

## Done when

- I-0025 is closed with that reason, and `design/issues/summary.md` agrees.
- `scripts/lint-md.sh` passes.

## Notes
