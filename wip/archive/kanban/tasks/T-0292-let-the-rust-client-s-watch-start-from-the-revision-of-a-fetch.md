---
id: T-0292
type: task
nature: remediation
title: Let the Rust client's watch start from the revision of a fetch
status: done
parent: S-0077
owner: alex
created: 2026-12-09T04:41:50Z
updated: 2026-12-09T05:24:07Z
transitions:
  - to: ready
    at: 2026-12-09T05:17:46Z
    by: agent-S-0077
  - to: in-progress
    at: 2026-12-09T05:17:46Z
    by: agent-S-0077
  - to: done
    at: 2026-12-09T05:24:07Z
    by: agent-S-0077
stream: S-0077
tags: [client-rust]
touches: [client-rust/src/restart.rs, client-rust/src/lib.rs, client-rust/README.md, client-rust/examples/restart_on_change.rs, client-rust/examples/echo.rs]
after: [T-0284]
usage:
  source: log
  seconds: 381
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 9
      output: 1797
      cache_read: 488677
      cache_write: 11975
      cost: 0.1039
---
# T-0292 Let the Rust client's watch start from the revision of a fetch

## Work

`watch_bundle` and `wait_for_restart` take positional arguments, so a new one would break their callers. Add `watch_bundle_from(client, namespace, service, revision, cancel)` and `wait_for_restart_from` beside them, each taking the revision of the fetch, and have the existing functions call them with an empty one. Export both from `lib.rs`. `watch_loop` starts its remembered revision from the argument, so the first `CURRENT` signals when it differs; an empty revision behaves as today. Update both examples to pass `bundle.revision`. In the README, replace the case of a change before the watch first opened with how to hand the revision over, and say that an older signet returns none. The Rust stubs are generated at build time from the schema of T-0284.

Waits for T-0284: the schema and the rule come from it.

## Done when

- A test seeds the watch with revision A, gets a first `CURRENT` of B, and gets one change signal.
- A test seeds A, gets `CURRENT` of A, and gets none. A watch started with `watch_bundle` signals nothing on its first `CURRENT`, as before.
- The existing callers of `watch_bundle` and `wait_for_restart` compile unchanged.
- `flai test` passes on the paths changed.

## Notes
