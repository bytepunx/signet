---
id: T-0268
type: task
nature: remediation
title: Report a change made while the Rust client's watch was closed
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:43:14Z
updated: 2026-12-09T01:19:11Z
transitions:
  - to: ready
    at: 2026-12-09T01:13:20Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:13:20Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:19:11Z
    by: agent-S-0074
stream: S-0074
tags: [client-rust]
touches: [client-rust/src/restart.rs, client-rust/README.md]
after: [T-0263]
usage:
  source: log
  seconds: 351
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 17
      output: 6262
      cache_read: 1795228
      cache_write: 29494
      cost: 0.3459
---
# T-0268 Report a change made while the Rust client's watch was closed

## Work

Apply the client rule of T-0263 in `watch_loop`. The remembered revision lives across reconnects of one watch.

The README says signet sends nothing on `WatchServiceBundle`, response headers included, until a change. A newer server answers at the open. Keep cancellation working against a server that does not, and keep its test.

Waits for T-0263: the stubs and the rule come from it.

## Done when

- A test drops the watch, reopens it with another revision, and gets one change signal.
- Tests get no signal for the first `CURRENT`, none for a reopen with the same revision, and none for a reconnect after a `CHANGED` that already carried that revision.
- `flai test` passes on the paths changed.

## Notes
