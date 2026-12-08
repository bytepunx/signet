---
id: D-0042
title: "signetd sends nothing, response headers included, before it has read the first lock request, and stays that way: a client must send that request without waiting on the server"
kind: answer
sources: [TH-0048, S-0038, I-0024]
topics: [restart-lock, client-rust, server, testing]
paths: [client-rust/src/restart.rs, client-rust/README.md, server/internal/api/locks.go]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0057, T-0186, TH-0071]
---

# D-0042 signetd sends nothing, response headers included, before it has read the first lock request, and stays that way: a client must send that request without waiting on the server

The Rust client's `acquire_lock` awaited the `AcquireRestartLock` call, which waits for response headers, before it sent its first request. signetd's handler begins by reading that request, so both sides waited forever.

On TH-0048 the planner asked whether signetd should also send headers as soon as the stream opens. The operator confirmed on 2026-12-06 that signetd stays unchanged and the fix stays in the clients. S-0038 fixed the Rust client; the Go, Python, TypeScript, C#, and Elixir clients did not need a change.

A fake stream has no response headers to wait for, so it cannot catch this. Test lock acquisition against a server that answers nothing until it has read the first request.

`WatchServiceBundle` likewise sends nothing until the first change. I-0024 records the effect on the Rust client's cancellation, found by reading and not run.

Sources: TH-0048, S-0038 (`wip/archive/agents/S-0038.md`, Context and Decisions), I-0024.
