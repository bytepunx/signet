---
id: T-0266
type: task
nature: remediation
title: Report a change made while the TypeScript client's watch was closed
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:43:09Z
updated: 2026-12-09T01:19:10Z
transitions:
  - to: ready
    at: 2026-12-09T01:13:18Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:13:19Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:19:10Z
    by: agent-S-0074
stream: S-0074
tags: [client-typescript]
touches: [client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/src/gen/signet/v1/secrets.ts, client-typescript/README.md]
after: [T-0263]
usage:
  source: log
  seconds: 351
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 4832
      cache_read: 1385168
      cache_write: 22757
      cost: 0.2669
---
# T-0266 Report a change made while the TypeScript client's watch was closed

## Work

Regenerate the stubs and apply the client rule of T-0263 in `runWatchLoop`. The remembered revision lives across reconnects of one watch. The README says that a change made in the gap is not signalled; correct it.

Waits for T-0263: the stubs and the rule come from it.

## Done when

- A test drops the watch, reopens it with another revision, and gets one change signal.
- Tests get no signal for the first `CURRENT`, none for a reopen with the same revision, and none for a reconnect after a `CHANGED` that already carried that revision.
- `flai test` passes on the paths changed.

## Notes
