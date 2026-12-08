---
id: I-0024
title: Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream
class: defect
status: closed
count: 1
first_reported: 2026-12-06T22:33:22Z
last_reported: 2026-12-06T22:33:22Z
updated: 2026-12-08T02:49:13Z
---

# I-0024 Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream

## Description
Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream

## Instances

### 2026-12-06T22:33:22Z
Story: S-0038.
Found by reading in S-0038, not run. signetd's WatchServiceBundle sends nothing, response headers included, until the first change. client-rust/src/restart.rs watch_loop awaits open() without also selecting on cancel, so cancelling watch_bundle or wait_for_restart does nothing while that call is pending. Changes are still delivered. Same cause as the restart-lock deadlock S-0038 fixed. Possible fix: select on cancel around open(), with a test against a silent in-process server.

## Remediation

Story S-0057 remediates this issue, created from it at 2026-12-07T23:52:34Z.
Closed 2026-12-08T02:49:13Z: Fixed by S-0057: watch_loop in client-rust/src/restart.rs now selects on cancel while it opens the bundle watch stream. The tests cancel_closes_watch_bundle_before_the_server_answers and cancel_stops_wait_for_restart_before_the_server_answers failed without the change and pass with it.
