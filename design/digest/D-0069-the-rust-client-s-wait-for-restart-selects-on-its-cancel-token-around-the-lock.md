---
id: D-0069
title: The Rust client's wait_for_restart selects on its cancel token around the lock wait, cancel branch first, so a cancel ends a queued wait
kind: cause
sources: [I-0040, S-0069]
topics: [restart-lock, client-rust, rust]
paths: [client-rust/src/restart.rs, client-rust/README.md]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0069 The Rust client's wait_for_restart selects on its cancel token around the lock wait, cancel branch first, so a cancel ends a queued wait

Cancelling the token had no effect while `wait_for_restart` waited for the restart lock. S-0069 selects on the token around `acquire_lock`, cancel branch first. The call returns `RestartError::Cancelled` and ends the lock stream, and a token cancelled before the lock wait sends no lock request.

A cancel during the debounce can still return `Cancelled` or `WatchStopped`. S-0069 documented that and did not change it, because the call ends either way.

The other clients were checked by reading, not run. Go, C#, and TypeScript pass their cancel to the lock wait. Python's `wait_for_restart` takes no cancel parameter. Elixir takes no cancel token: its `:timeout` option bounds the lock wait, and the wait for the change has no limit.

Sources: I-0040, S-0069 (`wip/archive/agents/S-0069.md`, Decisions).
