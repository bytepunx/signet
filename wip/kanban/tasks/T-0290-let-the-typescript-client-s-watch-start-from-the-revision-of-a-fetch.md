---
id: T-0290
type: task
nature: remediation
title: Let the TypeScript client's watch start from the revision of a fetch
status: backlog
parent: S-0077
owner: alex
created: 2026-12-09T04:41:43Z
updated: 2026-12-09T04:41:43Z
transitions: []
stream: S-0077
tags: [client-typescript]
touches: [client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/src/gen/signet/v1/secrets.ts, client-typescript/README.md]
after: [T-0284]
---
# T-0290 Let the TypeScript client's watch start from the revision of a fetch

## Work

Regenerate `client-typescript/src/gen/signet/v1/secrets.ts` from the schema of T-0284.

Add an optional `revision` to `WatchBundleOptions` and to the options of `waitForRestart`, and give it to `runWatchLoop` as the starting value of its remembered revision. The first `CURRENT` then signals when it differs; no `revision`, or an empty one, behaves as today. In the README, replace the sentence that says a change between the fetch and the first open is not signalled with how to pass `bundle.revision`, and say that an older signet returns none.

Waits for T-0284: the stubs and the rule come from it.

## Done when

- A test seeds the watch with revision A, gets a first `CURRENT` of B, and gets one change signal.
- A test seeds A, gets `CURRENT` of A, and gets none. A watch with no option signals nothing on its first `CURRENT`, as before.
- `flai test` passes on the paths changed.

## Notes
