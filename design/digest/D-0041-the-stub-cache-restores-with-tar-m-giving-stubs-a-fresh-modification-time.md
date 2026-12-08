---
id: D-0041
title: "The stub cache restores with `tar -m`, giving stubs a fresh modification time, because cargo compares times in a target volume the worktrees share"
kind: decision
sources: [S-0023]
topics: [buf, ci, scripts, client-rust]
paths: [scripts/buf-generate.sh, scripts/test-buf-generate.sh]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0056]
---

# D-0041 The stub cache restores with `tar -m`, giving stubs a fresh modification time, because cargo compares times in a target volume the worktrees share

S-0023 gave `scripts/buf-generate.sh` a cache of generated stubs that the worktrees share. An entry is a tar file renamed into place, so no run reads half of one.

It is extracted with `tar -m`, so restored stubs get a fresh modification time, as a generate gives them. The Rust target volume is shared between worktrees and cargo compares modification times. Do not restore the stubs with their stored times.

What is cached and the settings are in `docs/contributors/index.md`, under "Stub generation and the Buf Schema Registry".

Source: S-0023 (`wip/archive/agents/S-0023.md`, Decisions).
