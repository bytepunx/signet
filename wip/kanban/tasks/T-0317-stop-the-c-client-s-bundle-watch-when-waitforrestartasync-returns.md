---
id: T-0317
type: task
nature: remediation
title: "Stop the C# client's bundle watch when WaitForRestartAsync returns"
status: done
parent: S-0087
owner: alex
created: 2026-12-10T21:54:12Z
updated: 2026-12-10T22:11:50Z
transitions:
  - to: ready
    at: 2026-12-10T22:06:58Z
    by: agent-S-0087
  - to: in-progress
    at: 2026-12-10T22:06:58Z
    by: agent-S-0087
  - to: done
    at: 2026-12-10T22:11:50Z
    by: agent-S-0087
stream: S-0087
tags: [client-csharp]
touches: [client-csharp/Restart.cs, client-csharp/SignetClient.Tests/WatchTests.cs, client-csharp/README.md]
usage:
  source: log
  seconds: 292
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 25
      output: 9015
      cache_read: 1366947
      cache_write: 59624
      cost: 0.4284
---
# T-0317 Stop the C# client's bundle watch when WaitForRestartAsync returns

## Work

Waits for no task.

- Write the test first, in `client-csharp/SignetClient.Tests/WatchTests.cs`, and see it fail. The fake side reports one change and grants the lock. After `WaitForRestartAsync` returns the lock, the watch call's token must be cancelled. No test reaches `WaitForRestartAsync` today, so give it a fake gRPC client, such as a `SecretsServiceClient` over a fake `CallInvoker`, kept in the test file.
- Cover an error return too: a lock stream that ends before the lock is acquired must also cancel the watch.
- In `WaitForRestartCoreAsync` (`client-csharp/Restart.cs`), give `WatchBundleAsync` the token of a source linked to `cancellationToken`, and cancel and dispose that source in a `finally` around the rest of the method. Disposing alone does not cancel. Keep `cancellationToken` for `AcquireLockAsync`.
- Leave `WatchBundleAsync` and `WatchLoopAsync` in `client-csharp/Watch.cs` as they are: a caller's own watch still runs until its token is cancelled.
- Say in the XML doc of `WaitForRestartAsync` and in the README's restart text that its watch stops when the call returns. Where the README lists the tests, add the new one.

## Done when

- The new test failed before the fix and passes after it, for the returned lock and for the error return.
- The returned lock is still held after the watch has stopped.
- Cancelling the caller's token behaves as before.
- `flai test` passes on the changed paths.
- The XML doc and the README say the watch stops when `WaitForRestartAsync` returns.

## Notes
