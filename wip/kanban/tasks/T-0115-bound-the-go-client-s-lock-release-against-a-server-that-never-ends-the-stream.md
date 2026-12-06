---
id: T-0115
type: task
nature: remediation
title: Bound the Go client's lock release against a server that never ends the stream
status: done
parent: S-0036
owner: alex
created: 2026-11-29T13:35:41Z
updated: 2026-12-06T08:50:27Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: in-progress
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: done
    at: 2026-12-06T08:50:27Z
    by: agent-S-0036
stream: S-0036
tags: [client-go]
touches: [client-go/restart.go, client-go/restart_test.go, client-go/README.md]
usage:
  source: log
  seconds: 1138
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 6
      output: 1374
      cache_read: 366574
      cache_write: 15654
      cost: 0.0966
---
# T-0115 Bound the Go client's lock release against a server that never ends the stream

## Work

`Lock.Release` in `client-go/restart.go` calls `CloseSend` and then waits on `recvDoneCh` with no bound. Open the stream in `AcquireLock` with a context derived from the caller's, and keep its cancel function on the `Lock`. `Release` closes the send side, waits a short grace for the server to end the stream (1s proposed), then cancels the call, so that a server without the fix still frees the lock. Cancel the derived context also when acquisition fails, so that nothing leaks. A release that had to cancel returns no error. The exported API does not change.

In `restart_test.go`, let the fake stream keep its responses open after `CloseSend` until it is cancelled, as an old server does.

Say in `client-go/README.md` that `Release` returns within the grace even against such a server.

Waits for no task: it is tested against the fake.

## Done when

- A test releases a lock on a fake that never ends the stream after `CloseSend`; `Release` returns nil within a bound and the call was cancelled. The test hangs or fails on the code before the change.
- Against a fake that ends the stream, `Release` returns at once, and `Lost` stays silent in both cases.
- The existing `client-go` tests pass.
- The README states the behaviour.

## Notes
