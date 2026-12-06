---
id: T-0144
type: task
nature: remediation
title: Queue the first restart-lock request before the Rust client awaits the call
status: done
parent: S-0038
owner: alex
created: 2026-12-06T21:41:21Z
updated: 2026-12-06T22:29:28Z
transitions:
  - to: ready
    at: 2026-12-06T22:15:31Z
    by: agent-S-0038
  - to: in-progress
    at: 2026-12-06T22:15:31Z
    by: agent-S-0038
  - to: done
    at: 2026-12-06T22:29:28Z
    by: agent-S-0038
stream: S-0038
tags: [client-rust]
touches: [client-rust/src/restart.rs, client-rust/README.md]
usage:
  source: log
  seconds: 837
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 24
      output: 4988
      cache_read: 1810301
      cache_write: 26259
      cost: 0.3167
---
# T-0144 Queue the first restart-lock request before the Rust client awaits the call

## Work

`acquire_lock` in `client-rust/src/restart.rs` awaits `acquire_restart_lock` before `acquire_lock_with` sends the first request. tonic resolves that await on the response headers. signetd (`server/internal/api/locks.go`) sends nothing until it has read the first request. So both sides wait.

1. Write the test first, and see it time out. Serve an in-process fake on `127.0.0.1:0` with the generated `secrets_service_server`. The fake reads the first request before it returns any response, headers included, as signetd does. Call the public `acquire_lock` over a real channel, inside `tokio::time::timeout`, so that a deadlock fails the test instead of hanging it. The existing tests drive `acquire_lock_with` with a fake stream, which has no headers to wait for.
2. Cover both answers signetd gives first: `ACQUIRED`, and `QUEUE_POSITION` followed by `ACQUIRED`.
3. Fix it: put the initial request into the channel before the call is awaited. The channel's capacity is 4, so this does not block. The request must be sent once only.
4. Check what a refusal of the first request, such as `PERMISSION_DENIED`, now returns. It can arrive at the call itself, which maps to `RestartError::OpenStream`. Assert the variant a caller gets.
5. Add a dev-dependency feature in `client-rust/Cargo.toml` only if serving the fake needs one.
6. Update the lock section of `client-rust/README.md`: what it says about testing and cancellation must still be true.

Waits for no task.

## Done when

- A test calls `acquire_lock` against a server that sends nothing before the first request; it timed out before the fix and passes after it.
- `flai test` on the changed paths passes.
- `client-rust/README.md` is true of the new code.

## Notes
