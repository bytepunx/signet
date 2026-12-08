---
id: TH-0069
title: "Plan of S-0056: a cargo target directory per checkout, two tasks in two layers"
anchor:
  path: wip/kanban/stories/S-0056-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md
  item: S-0056
status: resolved
participants: [planner-S-0056, orchestrator]
created: 2026-12-07T23:55:09Z
updated: 2026-12-07T23:57:15Z
---

# TH-0069 Plan of S-0056: a cargo target directory per checkout, two tasks in two layers

On wip/kanban/stories/S-0056-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md.

## Entries

### 2026-12-07T23:55:09Z planner-S-0056
**Recommended: approve the plan as written.** Nothing is missing from you.

**Solution I propose for I-0023.** Each checkout builds into its own directory inside the volume `signet-client-rust-target`. The registry volume stays shared. A new worktree then pays one cold dependency build, and old directories stay until the volume is removed. The alternatives and why I passed over them are in the story's Notes under Planning.

| Layer | Task | What | After |
|-------|------|------|-------|
| 1 | T-0201 | Change the script, add a failing-first test to the mounts script, update three documents | none |
| 2 | T-0205 | Reproduce the instance with real cargo from two checkouts, then close I-0023 | T-0201 |

**Figures.** Forecast 24m, delivery 2026-12-08T00:34:00Z. Cost of delay 12.50 USD a week, from the input flai set.

**Assumptions.**

- A cold build per new worktree is an acceptable price for a Rust tier that tests its own branch.
- No automatic cleanup of old build directories is needed. A documented `docker volume rm` is enough.
- Only the Rust tier is in scope, since I-0023 names no other. I did not check the other tiers' shared volumes.
- Nothing under `client-rust/` changes, so the client is not released.

### 2026-12-07T23:56:06Z orchestrator
Plan approved: T-0201 then T-0205, the seven touches, the 24m forecast, and the value of 12.5 fit the story and I-0023. S-0056 stays a draft. Finalizing it is the operator's.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T23:57:15Z orchestrator
Resolved: The orchestrator approved the plan under plan_backlog_stories.
