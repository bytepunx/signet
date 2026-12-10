---
id: D-0078
title: A client's bundle watch stops only when its token is cancelled, not when its receiver is dropped, so the Rust wait_for_restart gives its watch a child token and holds the drop guard
kind: cause
sources: [I-0053, S-0084, I-0062, TH-0118]
topics: [restart-lock, client-rust, rust, client-go, client-typescript, client-csharp]
paths: [client-rust/src/restart.rs, client-rust/README.md, client-go/restart.go, client-typescript/src/restart.ts, client-csharp/Restart.cs]
date: 2026-12-10
status: active
absorbed_by: ""
asked_again: []
cited: [S-0087]
---

# D-0078 A client's bundle watch stops only when its token is cancelled, not when its receiver is dropped, so the Rust wait_for_restart gives its watch a child token and holds the drop guard

`wait_for_restart` in the Rust client started `watch_bundle` with the caller's token and dropped the receiver when it returned. `watch_loop` ignores the closed channel, so the watch stayed open and reconnected until the caller cancelled or the process exited.

S-0084 fixed it in `wait_for_restart_from`: the watch gets a child of the caller's token, and the call holds that child's drop guard. The watch then stops when the call returns the lock or an error, and when its future is dropped. The caller's token is not cancelled. A watch started with `watch_bundle` still runs until its token is cancelled.

I-0062 records the same leak in the Go, TypeScript, and C# clients, found by reading and not run. It suggests the same fix, with a test that sees the server's watch stream close. Python closes its watch in a `finally`, and Elixir stops its watcher before it takes the lock.

Sources: I-0053, I-0062, S-0084 (`wip/archive/agents/S-0084.md`, Decisions), TH-0118.
