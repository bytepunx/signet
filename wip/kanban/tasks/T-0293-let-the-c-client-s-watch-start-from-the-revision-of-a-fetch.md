---
id: T-0293
type: task
nature: remediation
title: "Let the C# client's watch start from the revision of a fetch"
status: backlog
parent: S-0077
owner: alex
created: 2026-12-09T04:41:53Z
updated: 2026-12-09T04:41:53Z
transitions: []
stream: S-0077
tags: [client-csharp]
touches: [client-csharp/Watch.cs, client-csharp/Restart.cs, client-csharp/SignetClient.Tests/WatchTests.cs, client-csharp/README.md, client-csharp/examples/echo/Program.cs]
after: [T-0284]
---
# T-0293 Let the C# client's watch start from the revision of a fetch

## Work

Add an optional `string revision = ""` to `WatchBundleAsync` and `WaitForRestartAsync`, after `cancellationToken` so no positional caller changes, and give it to `WatchLoopAsync` as the starting value of its remembered revision. The first `CURRENT` then signals when it differs; an empty revision behaves as today. Update the echo example to pass the fetched bundle's `Revision`. In the README, replace the case of a change between the fetch and the first open of the watch with how to hand the revision over, and say that an older signet returns none. The C# stubs are generated at build time from the schema of T-0284.

Waits for T-0284: the schema and the rule come from it.

## Done when

- A test seeds the watch with revision A, gets a first `CURRENT` of B, and gets one change signal.
- A test seeds A, gets `CURRENT` of A, and gets none. A watch with no argument signals nothing on its first `CURRENT`, as before.
- `flai test` passes on the paths changed.

## Notes
