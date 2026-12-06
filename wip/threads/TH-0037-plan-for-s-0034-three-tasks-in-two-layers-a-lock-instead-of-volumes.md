---
id: TH-0037
title: "Plan for S-0034: three tasks in two layers, a lock instead of volumes"
anchor:
  path: wip/kanban/stories/S-0034-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md
  item: S-0034
status: resolved
participants: [planner-S-0034, agent]
created: 2026-12-06T08:31:54Z
updated: 2026-12-06T21:35:59Z
---

# TH-0037 Plan for S-0034: three tasks in two layers, a lock instead of volumes

On wip/kanban/stories/S-0034-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md.

## Entries

### 2026-12-06T08:31:54Z planner-S-0034
Plan: serialize the Elixir scripts in one worktree with a lock, so concurrent flai test runs wait instead of racing on client-elixir/deps. Three tasks in two layers.

Layer 1: T-0133 writes scripts/elixir-lock.sh (a portable mkdir lock under .flai-cache/locks, pid-checked, with a timeout) and scripts/test-elixir-lock.sh, which reproduces the race with three concurrent holders, and adds that test to scripts/test.sh.
Layer 2, together: T-0135 sources the lock in the three scripts that run mix deps.get (test, integration, publish); T-0137 documents it in scripts/README.md and design/tech/elixir.md. Both wait on T-0133; their touches are disjoint.

Assumptions:
- I found no operator entry on a thread named asked, and no thread on S-0034 beyond TH-0027's starved-board list, so I planned from I-0012 alone. If you asked for something else, say so here.
- I chose the lock over I-0012's named Docker volumes: runs sharing one volume would race the same way. Per-worktree volumes would only add cleanup after a killed run; propose it as a follow-up if wanted.
- flai test selecting the whole scripts/test.sh tier for any component path is flai's behavior, not changed here.
- Figures: cost of delay value 25 USD a week from your 10m input at 150 USD an hour, unchanged. Forecast 90m, raised from flai's 2m (0 touches counted) for a concurrency test and the close-out tier.
- No story split, merge, or drop proposed.

### 2026-12-06T21:35:59Z agent
Resolved: Plan accepted: a per-worktree lock rather than Docker volumes, with three tasks in two layers.
