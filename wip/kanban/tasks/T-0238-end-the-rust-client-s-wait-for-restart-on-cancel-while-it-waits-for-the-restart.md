---
id: T-0238
type: task
nature: remediation
title: End the Rust client's wait_for_restart on cancel while it waits for the restart lock
status: backlog
parent: S-0069
owner: alex
created: 2026-12-09T00:39:54Z
updated: 2026-12-09T00:39:54Z
transitions: []
stream: S-0069
tags: [client-rust]
touches: [client-rust/src/restart.rs, client-rust/README.md, client-rust/examples/restart_on_change.rs]
---
# T-0238 End the Rust client's wait_for_restart on cancel while it waits for the restart lock

## Work

Waits for no task.

- Write the test first, in the `grpc_server` module of `client-rust/src/restart.rs`, and see it fail. The watch sends one change, the lock server answers only `QUEUE_POSITION`, and the token is cancelled once the lock request has reached the server. The fixture's watch handler sends no change today, so it needs one that does. The test uses zero debounce.
- In `wait_for_restart`, select on `cancel.cancelled()` around `acquire_lock` and return `RestartError::Cancelled`. Make the select `biased`, with the cancel branch first, so that a token cancelled after the first change sends no lock request.
- Dropping the `acquire_lock` future closes the stream, and signetd then drops the queued waiter or releases a granted lock (`server/internal/api/locks.go`). signetd stays unchanged. Never drop a returned `Lock` unreleased: its heartbeat task would keep holding it.
- Keep the public signature of `acquire_lock`.
- Say what cancel now does in the rustdoc of `wait_for_restart`, in the README's "Coordinated restarts" text and its test list, and in the comment and shutdown message of `client-rust/examples/restart_on_change.rs`, which say the cancel arrives before any change.

## Done when

- The new test failed before the fix and passes after it: `wait_for_restart` returns `RestartError::Cancelled` while the request is queued, and the server sees the lock stream end.
- `flai test` passes on the changed paths.
- The rustdoc, the README, and the example say that cancel ends the lock wait too.

## Notes
