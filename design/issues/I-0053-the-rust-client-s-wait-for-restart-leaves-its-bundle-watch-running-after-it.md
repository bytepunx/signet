---
id: I-0053
title: The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock
class: impression
status: closed
count: 1
first_reported: 2026-12-09T01:19:56Z
last_reported: 2026-12-09T01:19:56Z
updated: 2026-12-10T21:44:34Z
---

# I-0053 The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock

## Description
The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock

## Instances

### 2026-12-09T01:19:56Z
Story: S-0069.
Found by reading while working S-0069, not run. `wait_for_restart` in `client-rust/src/restart.rs` starts `watch_bundle` with the caller's token and drops the receiver when it returns. `watch_loop` stops only when that token is cancelled: it ignores the closed channel. So after a lock is returned, the watch stream stays open and reconnects until the caller cancels or the process exits. The intended caller releases the lock and exits at once, so the effect there is small. Elixir stops its watcher before it takes the lock; the other clients were not checked. Possible fix: give the watch a child token that `wait_for_restart` cancels when it returns.

## Remediation

Story S-0084 remediates this issue, created from it at 2026-12-10T20:36:43Z.
Closed 2026-12-10T21:44:34Z: S-0084 fixed it: wait_for_restart_from in client-rust/src/restart.rs gives its watch a child of the caller's token and holds that child's drop guard, so the watch stops when the call returns the lock or an error, and when its future is dropped. The caller's token is not cancelled. The test wait_for_restart_closes_its_watch_when_it_returns_the_lock reproduces the cause and failed before the fix; two more cover the error return and the dropped future. The same leak in the Go, TypeScript, and C# clients is I-0062.
