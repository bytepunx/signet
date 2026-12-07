---
id: T-0155
type: task
nature: remediation
title: Record the five publish failures in an issue, close it, and update the release docs
status: cancelled
parent: S-0042
owner: alex
created: 2026-12-07T01:38:10Z
updated: 2026-12-07T01:47:39Z
transitions:
  - to: cancelled
    at: 2026-12-07T01:47:39Z
    by: agent-S-0042
stream: S-0042
tags: [release]
touches: [design/issues/summary.md, docs/operators/release.md, design/system/release.md]
after: [T-0149, T-0150, T-0151, T-0152, T-0153, T-0154]
---
# T-0155 Record the five publish failures in an issue, close it, and update the release docs

## Work

Record one issue with `flai issue new` that gives each of the five failures, its run, its cause, and its fix, with `client-rust/v0.7.0` as an earlier instance of the Rust one. Close it with `flai issue close`; I-0031 describes the case where the issue file exists only in the main checkout. In `docs/operators/release.md`, say what the operator must set on each registry, and how to recover a release whose run failed: a re-run uses the tagged commit's files, so only a missing secret or registry setting can be cured by re-running. Update `design/system/release.md` where a fix changed how a release builds or publishes.

Waits for T-0149 to T-0154, since it names their fixes, and shares `design/issues/summary.md` with T-0152.

## Done when

- The issue is closed and names the five causes and fixes.
- The operator's release guide covers the recovery of a failed release run.
- `flai check --strict` and the markdown lint pass.

## Notes
- 2026-12-07T01:47:39Z: moved to cancelled: duplicate of the story agent's tasks T-0156 to T-0160
