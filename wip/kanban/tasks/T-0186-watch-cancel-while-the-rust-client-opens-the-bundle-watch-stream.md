---
id: T-0186
type: task
nature: remediation
title: Watch cancel while the Rust client opens the bundle watch stream
status: done
parent: S-0057
owner: alex
created: 2026-12-07T23:54:41Z
updated: 2026-12-08T02:48:37Z
transitions:
  - to: ready
    at: 2026-12-08T02:45:58Z
    by: agent-S-0057
  - to: in-progress
    at: 2026-12-08T02:45:58Z
    by: agent-S-0057
  - to: done
    at: 2026-12-08T02:48:37Z
    by: agent-S-0057
stream: S-0057
tags: [client-rust]
touches: [client-rust/src/restart.rs, client-rust/README.md]
usage:
  source: log
  seconds: 159
  estimated: true
  priced_by: estimate
  models:
    - model: claude-sonnet-5-5
      input: 18
      output: 107
      cache_read: 805749
      cache_write: 50241
      cost: 0.2615
---
# T-0186 Watch cancel while the Rust client opens the bundle watch stream

## Work

`watch_loop` in `client-rust/src/restart.rs` awaits `open()` without watching `cancel`. signetd's `WatchServiceBundle` sends nothing, response headers included, until the first change, so that await stays pending and cancelling does nothing.

- Write the test first and see it fail. In the `grpc_server` test module, serve a `watch_service_bundle` that records the call and never answers. Call the public `watch_bundle`, wait until the server has the call, cancel, and expect the receiver to close within the deadlock timeout.
- Cover `wait_for_restart` on the same server: after a cancel it returns `RestartError::WatchStopped`.
- Select on `cancel.cancelled()` around `open()` in `watch_loop`, and return when it wins. Dropping the pending future abandons the call.
- Say in `client-rust/README.md` that cancelling stops the watch while no change has arrived yet, and add the new test to its Testing list.

signetd stays unchanged (D-0042, TH-0048). Run the tests with `flai test client-rust/src/restart.rs client-rust/README.md`. Every worktree shares one cargo target volume (I-0023), so check that the output names the new tests.

## Done when

- The new tests fail without the change to `watch_loop` and pass with it.
- `scripts/test-client-rust.sh` passes, with and without `spiffe-workload`.
- `client-rust/README.md` describes the behaviour and the test.

## Notes
