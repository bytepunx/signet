---
id: T-0160
type: task
nature: remediation
title: Wire the tests, correct the release docs, and record the failures in a closed issue
status: done
parent: S-0042
owner: alex
created: 2026-12-07T01:38:24Z
updated: 2026-12-07T01:48:39Z
transitions:
  - to: ready
    at: 2026-12-07T01:48:39Z
    by: agent-S-0042
  - to: in-progress
    at: 2026-12-07T01:48:39Z
    by: agent-S-0042
  - to: done
    at: 2026-12-07T01:48:39Z
    by: agent-S-0042
stream: S-0042
tags: []
touches: [scripts/test.sh, scripts/README.md, docs/operators/release.md, design/system/release.md, design/issues/summary.md]
after: [T-0156, T-0157, T-0158, T-0159]
usage:
  source: log
  seconds: 0
  models: []
---
# T-0160 Wire the tests, correct the release docs, and record the failures in a closed issue

## Work

Wire the new script tests into `scripts/test.sh` and `scripts/README.md`. Correct the release runbook and design: a re-run uses the tagged commit, so a fix needs a new version. Record the failures in an issue and close it, and close I-0028.

Waits for T-0156, T-0157, T-0158, and T-0159: it indexes their scripts and records their fixes.

## Done when

- `scripts/test.sh` runs each new test
- The runbook and design describe what the workflows now do
- The issue is closed, naming the fixes

## Notes
