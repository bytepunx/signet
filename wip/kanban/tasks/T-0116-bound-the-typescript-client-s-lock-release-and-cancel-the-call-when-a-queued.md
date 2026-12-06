---
id: T-0116
type: task
nature: remediation
title: Bound the TypeScript client's lock release and cancel the call when a queued acquire is aborted
status: done
parent: S-0036
owner: alex
created: 2026-11-29T13:35:45Z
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
tags: [client-typescript]
touches: [client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/README.md]
usage:
  source: log
  seconds: 1138
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 6
      output: 1356
      cache_read: 361852
      cache_write: 15452
      cost: 0.0953
---
# T-0116 Bound the TypeScript client's lock release and cancel the call when a queued acquire is aborted

## Work

`Lock.release()` in `client-typescript/src/restart.ts` calls `closeSend()` and then awaits `recvDone` with no bound. Add a cancel to `LockStream`, implemented with the grpc-js call's `cancel()` in `lockStreamFromGrpc`. Make it optional on the interface: `LockStream` is exported from `src/index.ts`, and a patch release must not break an implementer. `release()` closes the send side, waits a short grace for the server to end the stream (1s proposed), then cancels, and does not wait on `recvDone` for longer than that.

The abort path of `acquireLockWithStream` only calls `closeSend()` while still queued. Cancel the call there too, so that a server without the fix does not grant the lock to a waiter that gave up.

In `restart.test.ts`, let `FakeLockStream` stay open after `closeSend()` until cancelled, as an old server does.

Say in `client-typescript/README.md` that `release()` resolves even against such a server.

Waits for no task: it is tested against the fake.

## Done when

- A test releases a lock on a fake that never ends the stream; `release()` resolves within a bound and the stream was cancelled. The test hangs or fails on the code before the change.
- A test aborts a queued acquire and sees the stream cancelled.
- `lost` does not settle on an intentional release.
- The existing `client-typescript` tests pass, and the README states the behaviour.

## Notes
