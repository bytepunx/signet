---
id: D-0048
title: "A shell lock here is a `mkdir` lock whose holder is the file name `owner.<pid>`, so only the waiter whose `rm` succeeds removes a stale lock"
kind: decision
sources: [S-0034, I-0012]
topics: [scripts, testing, client-elixir]
paths: [scripts/elixir-lock.sh, scripts/test-elixir-lock.sh]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0048 A shell lock here is a `mkdir` lock whose holder is the file name `owner.<pid>`, so only the waiter whose `rm` succeeds removes a stale lock

S-0034 serialized the Elixir scripts of one worktree, because concurrent runs corrupted `client-elixir/deps` (I-0012). It kept a `mkdir` lock, not `flock`, which macOS does not ship.

> The holder's pid is the file name `owner.<pid>`, and a stale lock is removed only by the waiter whose `rm` of that file succeeds. With a pid written into one fixed file, two waiters could both judge the holder dead and one would remove the other's new lock.

What the lock covers and how to recover are in `design/tech/elixir.md`, under "Building and testing".

Sources: S-0034 (`wip/archive/agents/S-0034.md`, Decisions), I-0012.
