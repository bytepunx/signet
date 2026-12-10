---
id: T-0308
type: task
nature: improvement
title: Stop the Rust client's bundle watch when wait_for_restart returns
status: backlog
parent: S-0084
owner: alex
created: 2026-12-10T20:39:37Z
updated: 2026-12-10T20:39:37Z
transitions: []
stream: S-0084
tags: [client-rust]
touches: [client-rust/src/restart.rs, client-rust/README.md]
---
# T-0308 Stop the Rust client's bundle watch when wait_for_restart returns

## Work

Waits for no task.

- Write the test first, in the `grpc_server` module of `client-rust/src/restart.rs`, and see it fail. The server reports one change and grants the lock. `wait_for_restart` returns it, and the server must then see its watch response stream close. The fixture's `Watch::OneChange` holds that stream but reports its close to nobody, so it needs a signal, and the lock handler needs to grant.
- Cover an error return too: a lock stream that ends before the lock is acquired (`ClosedBeforeAcquired`) must also close the watch.
- In `wait_for_restart_from`, give the watch a child of the caller's token and hold its drop guard (`cancel.child_token()`, then `drop_guard()`). The watch then stops on every return and when the future is dropped. Cancelling the caller's token still stops it.
- Leave `watch_bundle`, `watch_bundle_from`, and `watch_loop` as they are: a caller's own watch still runs until its token is cancelled.
- Say in the rustdoc of `wait_for_restart`, and in the README's "Coordinated restarts" text, that its watch stops when the call returns. Add the new test to the README's test list.

## Done when

- The new test failed before the fix and passes after it, for the returned lock and for the error return.
- Cancelling the caller's token behaves as before: the existing cancel tests pass unchanged in what they assert.
- `flai test` passes on the changed paths.
- The rustdoc and the README say the watch stops when `wait_for_restart` returns.

## Notes
