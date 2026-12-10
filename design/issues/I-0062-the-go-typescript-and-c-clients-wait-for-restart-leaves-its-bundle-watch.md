---
id: I-0062
title: "The Go, TypeScript, and C# clients' wait for restart leaves its bundle watch running after it returns"
class: defect
status: closed
count: 1
first_reported: 2026-12-10T21:44:31Z
last_reported: 2026-12-10T21:44:31Z
updated: 2026-12-10T22:13:57Z
---

# I-0062 The Go, TypeScript, and C# clients' wait for restart leaves its bundle watch running after it returns

## Description
The Go, TypeScript, and C# clients' wait for restart leaves its bundle watch running after it returns

## Instances

### 2026-12-10T21:44:31Z
Story: S-0084.
Found by reading while working S-0084, not run. The same leak I-0053 recorded in the Rust client is in three others. Each starts its watch with the caller's own cancel and never stops it when it returns the lock or an error: `WaitForRestart` in `client-go/restart.go` passes `ctx` to `WatchBundle`; `waitForRestart` in `client-typescript/src/restart.ts` passes `opts.signal` to `watchBundle` and never closes the watch; `WaitForRestartCoreAsync` in `client-csharp/Restart.cs` passes `cancellationToken` to `WatchBundleAsync`. So the watch stays open and reconnects until the caller cancels or the process exits. The intended caller releases the lock and exits at once, so the effect there is small. Python closes its watch in a `finally`, and Elixir stops its watcher before it takes the lock. Possible fix, as in Rust: give the watch a cancel of its own, tied to the caller's, and cancel it on every way out, with a test that sees the server's watch stream close.

## Remediation

Story S-0087 remediates this issue, created from it at 2026-12-10T21:51:07Z.
Closed 2026-12-10T22:13:57Z: Fixed by S-0087: each client's wait for restart now gives its watch a cancel of its own, tied to the caller's, and cancels it on every way out, while the lock request keeps the caller's. Go: WaitForRestart defers the cancel of a child context; TestWaitForRestart_StopsItsWatch in client-go/restart_test.go. TypeScript: waitForRestart aborts its own AbortController in a finally; the waitForRestart tests in client-typescript/src/restart.test.ts. C#: WaitForRestartCoreAsync cancels a linked CancellationTokenSource in a finally; the two WaitForRestart_StopsItsWatch tests in client-csharp/SignetClient.Tests/WatchTests.cs. The tests run against fakes and see the client cancel its watch call.
