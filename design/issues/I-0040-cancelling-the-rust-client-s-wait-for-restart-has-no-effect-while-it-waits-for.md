---
id: I-0040
title: Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock
class: defect
status: closed
count: 1
first_reported: 2026-12-08T02:49:15Z
last_reported: 2026-12-08T02:49:15Z
updated: 2026-12-09T01:18:38Z
---

# I-0040 Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock

## Description
Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock

## Instances

### 2026-12-08T02:49:15Z
Story: S-0057.
Found by reading while planning and working S-0057, not run. `wait_for_restart` in `client-rust/src/restart.rs` ends with `acquire_lock(client, namespace, service, ttl).await`, with no select on its `cancel` token. A cancel while the replica is queued for the lock therefore does nothing until signetd grants the lock or ends the stream. With a zero debounce, a cancel after the first change is not checked at all. Possible fix: select on `cancel.cancelled()` around `acquire_lock` and return `RestartError::Cancelled`, with a test against an in-process server that queues the request. The other five clients were not checked.

## Remediation

Story S-0069 remediates this issue, created from it at 2026-12-09T00:36:52Z.
Closed 2026-12-09T01:18:38Z: Fixed by S-0069. The Rust client's wait_for_restart now selects on its cancel token around acquire_lock, cancel branch first: it returns RestartError::Cancelled and ends the lock stream, and a token cancelled before the lock wait sends no lock request. The tests cancel_stops_wait_for_restart_while_queued_for_the_lock and a_cancel_before_the_lock_wait_sends_no_lock_request in client-rust/src/restart.rs reproduce the cause. The other clients, checked by reading and not run: Go, C#, and TypeScript pass their cancel to the lock wait. Python's wait_for_restart takes no cancel parameter. Elixir's takes no cancel token either: its :timeout option bounds the lock wait, and the wait for the change has no limit.
