---
id: T-0118
type: task
nature: remediation
title: "Bound the C# client's lock release against a server that never ends the stream"
status: done
parent: S-0036
owner: alex
created: 2026-11-29T13:35:52Z
updated: 2026-12-06T08:50:30Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: in-progress
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: done
    at: 2026-12-06T08:50:30Z
    by: agent-S-0036
stream: S-0036
tags: [client-csharp]
touches: [client-csharp/Lock.cs, client-csharp/SignetClient.Tests/Fakes/FakeLockStream.cs, client-csharp/SignetClient.Tests/LockTests.cs, client-csharp/README.md]
usage:
  source: log
  seconds: 1141
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 9
      output: 1924
      cache_read: 513401
      cache_write: 21924
      cost: 0.1353
---
# T-0118 Bound the C# client's lock release against a server that never ends the stream

## Work

I-0018 names Node and Go, but `Lock.ReleaseAsync` in `client-csharp/Lock.cs` has the same unbounded wait: it calls `CloseSendAsync` and then awaits `_recvTask`. Add a cancel to the internal `ILockStream`, implemented in `GrpcLockStream` by disposing the call. `ReleaseAsync` closes the send side, waits a short grace for the receive loop (1s proposed), then cancels. A cancel after release is not reported as a lost lock. The public API does not change.

Let `FakeLockStream` stay open after `CloseSendAsync` until cancelled, as an old server does.

Say in `client-csharp/README.md` that `ReleaseAsync` completes even against such a server.

Waits for no task: it is tested against the fake.

## Done when

- A test releases a lock on a fake that never ends the stream; `ReleaseAsync` completes within a bound and the call was cancelled. The test hangs or fails on the code before the change.
- `Lost` does not complete on an intentional release.
- The existing `client-csharp` tests pass.
- The README states the behaviour.

## Notes
