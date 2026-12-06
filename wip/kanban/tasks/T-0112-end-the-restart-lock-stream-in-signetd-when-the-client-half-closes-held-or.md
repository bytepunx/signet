---
id: T-0112
type: task
nature: remediation
title: End the restart-lock stream in signetd when the client half-closes, held or queued
status: done
parent: S-0036
owner: alex
created: 2026-11-29T13:35:31Z
updated: 2026-12-06T08:50:24Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: in-progress
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: done
    at: 2026-12-06T08:50:24Z
    by: agent-S-0036
stream: S-0036
tags: [server]
touches: [server/internal/api/locks.go, server/internal/api/locks_test.go, server/docs/restart-lock.md]
usage:
  source: log
  seconds: 1135
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 6
      output: 1318
      cache_read: 351748
      cache_write: 15021
      cost: 0.0927
---
# T-0112 End the restart-lock stream in signetd when the client half-closes, held or queued

## Work

In `server/internal/api/locks.go`, the goroutine that reads the client's messages tells `AcquireRestartLock` when `Recv` returns `io.EOF`, for example by closing a channel. `holdLock` then returns nil, so its deferred `Release` frees the lock and the stream ends. The queued wait loop (step 6) returns on the same signal, so its deferred `Dequeue` removes the waiter: today a waiter that half-closed is still granted the lock later and holds it until its connection drops.

Signal only on `io.EOF`. Any other receive error already cancels the context, which both loops watch.

In `locks_test.go`, give `fakeLockStream` a half-close that makes `Recv` return `io.EOF`. Add one test for a held lock and one for a queued waiter.

Bring `server/docs/restart-lock.md` and the doc comments in `locks.go` in step: a half-close releases a held lock and leaves the queue, and the server then ends the stream. Leave the `.proto` comments alone.

Waits for no task.

## Done when

- A test half-closes a held lock's stream; the handler returns nil without the context being cancelled, and a second caller acquires the lock. The test fails on the code before the change.
- A test half-closes a queued stream; the handler returns, the waiter leaves the queue, and it is not granted the lock when the holder releases.
- The existing lock tests pass.
- `server/docs/restart-lock.md` says what a half-close does, held and queued.

## Notes
