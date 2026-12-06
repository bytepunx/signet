---
id: T-0141
type: task
nature: feature
title: Close I-0015 with what fixed it
status: done
parent: S-0039
owner: alex
created: 2026-12-06T21:36:42Z
updated: 2026-12-06T22:13:21Z
transitions:
  - to: ready
    at: 2026-12-06T21:36:47Z
    by: alex
  - to: in-progress
    at: 2026-12-06T22:13:19Z
    by: agent-S-0039
  - to: done
    at: 2026-12-06T22:13:21Z
    by: agent-S-0039
stream: S-0039
tags: []
touches: [design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/summary.md]
after: [T-0140]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 438
      cache_read: 156186
      cache_write: 2613
      cost: 0.0297
---
# T-0141 Close I-0015 with what fixed it

## Work

Close I-0015 with `flai issue close I-0015 --reason`, saying what fixed it.

Second layer: waits for T-0140, because the reason names the fix and what verified it.

## Done when

- I-0015 is closed with its reason, and `design/issues/summary.md` no longer lists it as open.

## Notes
