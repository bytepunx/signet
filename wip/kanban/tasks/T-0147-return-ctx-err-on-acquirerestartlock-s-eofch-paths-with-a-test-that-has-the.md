---
id: T-0147
type: task
nature: feature
title: Return ctx.Err() on AcquireRestartLock's eofCh paths, with a test that has the stream cancelled and Recv failed before the handler selects
status: done
parent: S-0041
owner: alex
created: 2026-12-06T23:46:34Z
updated: 2026-12-06T23:52:46Z
transitions:
  - to: ready
    at: 2026-12-06T23:46:35Z
    by: alex
  - to: in-progress
    at: 2026-12-06T23:47:06Z
    by: agent-S-0041
  - to: done
    at: 2026-12-06T23:52:46Z
    by: agent-S-0041
stream: S-0041
tags: []
touches: [server/internal/api/locks.go, server/internal/api/locks_test.go]
usage:
  source: log
  seconds: 340
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 14
      output: 3956
      cache_read: 852379
      cache_write: 26031
      cost: 0.2269
---
# T-0147 Return ctx.Err() on AcquireRestartLock's eofCh paths, with a test that has the stream cancelled and Recv failed before the handler selects

## Work

In `server/internal/api/locks.go`, return `stream.Context().Err()` wherever the handler ends because `eofCh` is closed: the check before the first acquisition, the wait loop's case, the check on `waiter.notify`, and `holdLock`'s case. It is nil on a half-close and `context.Canceled` on a cancel. In `locks_test.go`, add a test that cancels the stream and lets `Recv` fail before the handler selects, for a queued waiter and for a holder, repeated often enough that the old code cannot pass by chance.

## Done when

- The new tests fail against `main`'s `locks.go` and pass with the change.
- The half-close tests still return nil.

## Notes
