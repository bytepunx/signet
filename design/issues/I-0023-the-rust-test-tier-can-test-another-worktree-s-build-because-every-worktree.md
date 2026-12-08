---
id: I-0023
title: The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume
class: defect
status: closed
count: 1
cost: 5m
first_reported: 2026-12-06T22:33:20Z
last_reported: 2026-12-06T22:33:20Z
updated: 2026-12-08T02:55:05Z
---

# I-0023 The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume

## Description
The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume

## Instances

### 2026-12-06T22:33:20Z
Story: S-0038.
scripts/test-client-rust.sh mounts every worktree's client-rust at /app with the one volume signet-client-rust-target. cargo judges freshness by mtime, so a build another worktree made after this one's sources were written counts as fresh. In S-0038 a filtered run found 0 of the new tests (34 filtered out) until the sources were touched. A passing Rust tier, in a close-out too, may therefore not test the branch. Possible fix: a target volume per worktree, or touch the sources before cargo test.

## Remediation

Story S-0056 remediates this issue, created from it at 2026-12-07T23:52:34Z.
Closed 2026-12-08T02:55:05Z: Fixed by S-0056: scripts/test-client-rust.sh builds into a directory per checkout in the signet-client-rust-target volume, and scripts/test-client-rust-mounts.sh fails when two checkouts share one. Reproduced with real cargo: when another checkout built between a run's stub generation and its cargo step, main's script ran 0 of 1 new test and the new script ran it.
