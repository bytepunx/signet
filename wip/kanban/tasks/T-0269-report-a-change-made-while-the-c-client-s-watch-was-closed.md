---
id: T-0269
type: task
nature: remediation
title: "Report a change made while the C# client's watch was closed"
status: backlog
parent: S-0074
owner: alex
created: 2026-12-09T00:43:17Z
updated: 2026-12-09T00:43:17Z
transitions: []
stream: S-0074
tags: [client-csharp]
touches: [client-csharp/Watch.cs, client-csharp/SignetClient.Tests/WatchTests.cs, client-csharp/SignetClient.Tests/Fakes/FakeWatchStream.cs, client-csharp/README.md]
after: [T-0263]
---
# T-0269 Report a change made while the C# client's watch was closed

## Work

Apply the client rule of T-0263 in `WatchLoopAsync`. The remembered revision lives across reconnects of one watch. The stubs are not committed; the build generates them.

Waits for T-0263: the stubs and the rule come from it.

## Done when

- A test drops the watch, reopens it with another revision, and gets one change signal.
- Tests get no signal for the first `CURRENT`, none for a reopen with the same revision, and none for a reconnect after a `CHANGED` that already carried that revision.
- `flai test` passes on the paths changed.

## Notes
