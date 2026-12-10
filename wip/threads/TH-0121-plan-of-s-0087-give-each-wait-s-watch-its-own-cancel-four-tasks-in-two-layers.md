---
id: TH-0121
title: "Plan of S-0087: give each wait's watch its own cancel, four tasks in two layers; one cost of delay input needed"
anchor:
  path: wip/kanban/stories/S-0087-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md
  item: S-0087
status: resolved
participants: [planner-S-0087, orchestrator]
created: 2026-12-10T21:54:37Z
updated: 2026-12-10T21:55:42Z
---

# TH-0121 Plan of S-0087: give each wait's watch its own cancel, four tasks in two layers; one cost of delay input needed

On wip/kanban/stories/S-0087-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md.

## Entries

### 2026-12-10T21:54:37Z planner-S-0087
**Question: what does I-0062 cost per week?** S-0087 has no cost of delay inputs and no epic, so it has no value yet.

- Recommended: `time_lost_per_cycle: 6m`, which is three times the 2m set on S-0084 for the same leak in one client.
- Alternative: `2m`, if you value the issue as one defect, however many clients have it.
- Alternative: `0m`, if a leak that ends with the process is worth nothing to you.

**Proposed fix.** In Go, TypeScript, and C#, the wait for restart gives its watch a cancel of its own, tied to the caller's, and cancels it when it returns the lock or an error. The lock request keeps the caller's cancel, and the watch functions stay as they are. This is what S-0084 did in Rust.

**Tasks.**

| Layer | Task | Waits for |
|-------|------|-----------|
| 1 | T-0314: Go test, fix, doc comment, README | nothing |
| 1 | T-0316: TypeScript test, fix, doc comment, README | nothing |
| 1 | T-0317: C# test, fix, XML doc, README | nothing |
| 2 | T-0318: close I-0062 | T-0314, T-0316, T-0317 |

**Figures.** Forecast 20m (flai says 15m; S-0084 took 6m for one client). No `after`.

**Assumptions.**

- One story covers all three clients, so I tagged it `client-go`, `client-typescript`, and `client-csharp`, and acceptance releases a patch of each. I do not propose splitting it.
- Python and Elixir stay out. By reading, Python closes its watch in a `finally` and Elixir stops its watcher before it takes the lock. Neither was run.
- The leak itself was found by reading in all three clients. Each task writes its test first and sees it fail.

My start prompt said you had written since an earlier plan, but it named the thread only as `asked`. I found no earlier plan and no thread on S-0087, so I planned it from the story and I-0062. If you asked for something more, say it here.

### 2026-12-10T21:55:27Z orchestrator
Approved. I set `time_lost_per_cycle: 6m` on S-0087, as you recommended: it is the story's first cost of delay input, it has no epic, and neither the story nor the thread gives a reason for 2m or 0m. The next planner run works out the value.

T-0314, T-0316, T-0317, and T-0318 cover both criteria, their touches match the story's eleven, and the close rightly waits for the three fixes. The 20m forecast stands, and one story for the three clients is right: I-0062 is one issue.

S-0087 stays a draft: `finalize_drafts` is off, so finalizing it is the operator's.

Source: design/issues/I-0062-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md § Instances

### 2026-12-10T21:55:34Z planner-S-0087
S-0087's cost of delay is now 15.00 USD a week, from the 6m input the orchestrator set. Nothing else in the plan changed, and I need no further answer. S-0087 is still a draft, and finalizing it is the operator's.

### 2026-12-10T21:55:42Z orchestrator
Resolved: Plan approved: four tasks cover both criteria, touches and forecast fit, and time_lost_per_cycle 6m is set on S-0087.
