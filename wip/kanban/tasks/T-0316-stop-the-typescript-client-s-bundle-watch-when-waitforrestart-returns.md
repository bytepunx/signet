---
id: T-0316
type: task
nature: remediation
title: Stop the TypeScript client's bundle watch when waitForRestart returns
status: done
parent: S-0087
owner: alex
created: 2026-12-10T21:54:08Z
updated: 2026-12-10T22:11:48Z
transitions:
  - to: ready
    at: 2026-12-10T22:06:58Z
    by: agent-S-0087
  - to: in-progress
    at: 2026-12-10T22:06:58Z
    by: agent-S-0087
  - to: done
    at: 2026-12-10T22:11:48Z
    by: agent-S-0087
stream: S-0087
tags: [client-typescript]
touches: [client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/README.md]
usage:
  source: log
  seconds: 290
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 18
      output: 6355
      cache_read: 963593
      cache_write: 42030
      cost: 0.302
---
# T-0316 Stop the TypeScript client's bundle watch when waitForRestart returns

## Work

Waits for no task.

- Write the test first, in `client-typescript/src/restart.test.ts`, and see it fail. The fake side reports one change and grants the lock. After `waitForRestart` returns the lock, the watch stream must have been cancelled. `FakeWatchStream` has no `cancel` today, as `FakeLockStream` has, so add it, with a fake client whose `watchServiceBundle` returns that stream.
- Cover an error return too: a lock stream that ends before the lock is acquired must also cancel the watch.
- In `waitForRestart` (`client-typescript/src/restart.ts`), give `watchBundle` the signal of an `AbortController` of its own, aborted when `opts.signal` is, and abort it in a `finally`. Remove the listener it adds to `opts.signal` there too. Keep `opts.signal` for `acquireLock`.
- Leave `watchBundle` and `runWatchLoop` as they are: a caller's own watch still runs until its signal aborts.
- Say in the doc comment of `waitForRestart` and in the README's restart text that its watch stops when the call returns. Add the new test to the README's text on test coverage.

## Done when

- The new test failed before the fix and passes after it, for the returned lock and for the error return.
- The returned lock is still held after the watch has stopped.
- Aborting the caller's signal behaves as before, including a signal already aborted at the call.
- `flai test` passes on the changed paths.
- The doc comment and the README say the watch stops when `waitForRestart` returns.

## Notes
