---
id: T-0272
type: task
nature: remediation
title: Close I-0048 with what fixed it
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:43:28Z
updated: 2026-12-09T01:27:14Z
transitions:
  - to: ready
    at: 2026-12-09T01:27:12Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:27:12Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:27:14Z
    by: agent-S-0074
stream: S-0074
tags: []
touches: [design/issues/I-0048-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md, design/issues/summary.md]
after: [T-0271]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 3
      output: 1005
      cache_read: 288190
      cache_write: 4735
      cost: 0.0555
---
# T-0272 Close I-0048 with what fixed it

## Work

Close the issue with `flai issue close I-0048 --reason`, saying that the server sends the bundle's revision when a watch opens and each client compares it. Name the cases T-0271 documents as still open.

Waits for T-0271, so the issue closes only once the fix is built, tested, and documented.

## Done when

- `flai issue list` shows I-0048 closed with the reason.
- `design/issues/summary.md` is current.

## Notes
