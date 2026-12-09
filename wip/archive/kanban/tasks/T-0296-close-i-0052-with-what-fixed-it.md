---
id: T-0296
type: task
nature: remediation
title: Close I-0052 with what fixed it
status: done
parent: S-0077
owner: alex
created: 2026-12-09T04:42:05Z
updated: 2026-12-09T05:26:55Z
transitions:
  - to: ready
    at: 2026-12-09T05:26:53Z
    by: agent-S-0077
  - to: in-progress
    at: 2026-12-09T05:26:53Z
    by: agent-S-0077
  - to: done
    at: 2026-12-09T05:26:55Z
    by: agent-S-0077
stream: S-0077
tags: [docs]
touches: [design/issues/I-0052-a-bundle-change-made-between-a-service-s-first-fetch-and-the-first-open-of-its.md, design/issues/summary.md]
after: [T-0295]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 3
      output: 626
      cache_read: 170147
      cache_write: 4169
      cost: 0.0362
---
# T-0296 Close I-0052 with what fixed it

## Work

Run `flai issue close I-0052 --reason` saying what fixed it: `GetServiceBundle` returns the bundle's revision, and each client's watch starts from the one a caller hands it. Name the ADR of T-0284. Commit what the command changes, `design/issues/summary.md` among it.

Waits for T-0295: close the issue only once the code and the docs that describe the fix are done.

## Done when

- I-0052 is closed and its reason names the fix and the ADR.
- `design/issues/summary.md` no longer lists I-0052 as open.
- `flai check --strict` passes.

## Notes
