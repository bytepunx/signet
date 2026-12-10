---
id: T-0314
type: task
nature: remediation
title: Stop the Go client's bundle watch when WaitForRestart returns
status: done
parent: S-0087
owner: alex
created: 2026-12-10T21:53:48Z
updated: 2026-12-10T22:11:46Z
transitions:
  - to: ready
    at: 2026-12-10T22:06:57Z
    by: agent-S-0087
  - to: in-progress
    at: 2026-12-10T22:06:58Z
    by: agent-S-0087
  - to: done
    at: 2026-12-10T22:11:46Z
    by: agent-S-0087
stream: S-0087
tags: [client-go]
touches: [client-go/restart.go, client-go/restart_test.go, client-go/README.md]
usage:
  source: log
  seconds: 288
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 16
      output: 5862
      cache_read: 888862
      cache_write: 38771
      cost: 0.2786
---
# T-0314 Stop the Go client's bundle watch when WaitForRestart returns

## Work

Waits for no task.

- Write the test first, in `client-go/restart_test.go`, and see it fail. The fake side reports one change and grants the lock. After `WaitForRestart` returns the lock, the watch stream must be seen to close. `fakeWatchStream` ignores cancellation today, so give the test a fake `SecretsServiceClient` that reports when the watch's context is done, or an in-process server as `client-go/expiry_test.go` does.
- Cover an error return too: a lock request that fails after the change must also close the watch.
- In `WaitForRestart` (`client-go/restart.go`), give `WatchBundle` a context of its own, made with `context.WithCancel(ctx)`, and defer its cancel. Keep `ctx` for `AcquireLock`, so that stopping the watch does not end the lock stream.
- Leave `WatchBundle` and `watchLoop` as they are: a caller's own watch still runs until its context is cancelled.
- Say in the doc comment of `WaitForRestart` and in the README's restart text that its watch stops when the call returns. Where the README lists the tests, add the new one.

## Done when

- The new test failed before the fix and passes after it, for the returned lock and for the error return.
- The returned lock is still held after the watch has stopped.
- Cancelling the caller's context behaves as before.
- `flai test` passes on the changed paths.
- The doc comment and the README say the watch stops when `WaitForRestart` returns.

## Notes
