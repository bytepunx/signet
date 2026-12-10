---
id: I-0053
title: The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock
class: impression
status: open
count: 1
first_reported: 2026-12-09T01:19:56Z
last_reported: 2026-12-09T01:19:56Z
updated: 2026-12-10T20:36:43Z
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
