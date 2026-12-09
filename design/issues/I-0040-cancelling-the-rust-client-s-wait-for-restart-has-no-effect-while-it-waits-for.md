---
id: I-0040
title: Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock
class: defect
status: open
count: 1
first_reported: 2026-12-08T02:49:15Z
last_reported: 2026-12-08T02:49:15Z
updated: 2026-12-09T00:36:52Z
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
