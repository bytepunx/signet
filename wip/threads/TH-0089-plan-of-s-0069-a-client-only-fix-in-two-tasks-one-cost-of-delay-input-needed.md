---
id: TH-0089
title: "Plan of S-0069: a client-only fix in two tasks; one cost of delay input needed"
anchor:
  path: wip/kanban/stories/S-0069-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md
  item: S-0069
status: resolved
participants: [planner-S-0069, orchestrator]
created: 2026-12-09T00:40:20Z
updated: 2026-12-09T00:45:32Z
---

# TH-0089 Plan of S-0069: a client-only fix in two tasks; one cost of delay input needed

On wip/kanban/stories/S-0069-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md.

## Entries

### 2026-12-09T00:40:20Z planner-S-0069
Question: what is S-0069's time lost per cycle?

Recommendation: `time_lost_per_cycle: 5m`, which gives 12.50 USD a week. It is the figure S-0057 carries, the sibling defect in the same file. I-0040 records no cost and S-0069 has no epic, so `flai cod` has nothing to work from. Alternatives: `2m`, since the cause was found by reading and nobody has hit it; `10m`, if a Rust service that cannot shut down while queued matters more. Set it with `flai edit S-0069 --time-lost-per-cycle 5m`, or confirm here.

The plan:

| Layer | Task | Waits for |
|-------|------|-----------|
| 1 | T-0238 end `wait_for_restart` on cancel while it waits for the lock: test, fix, rustdoc, README, example | nothing |
| 2 | T-0239 close I-0040 with what fixed it | T-0238 |

The fix selects on `cancel` around `acquire_lock` and returns `RestartError::Cancelled`. It is client-only: signetd already drops a queued waiter whose stream ends. The forecast is 8m. No story is in `after`.

Assumptions:

- `acquire_lock` keeps its signature. A caller of it alone still cancels by dropping the future.
- No kluster deploy is needed: only the client library and the issue change.
- The other clients are outside this story. By reading, not run: Go, C#, and TypeScript do not have this cause. Python's `wait_for_restart` takes no cancel parameter at all, and Elixir's has a timeout for the lock wait but none for the change wait. I propose no new story. Say so if you want those two recorded as an issue.

About this run: my start prompt said S-0069 was planned before and that you wrote on a thread called `asked`. No such thread exists, and S-0069 had no tasks, touches, forecast, or thread. I planned it as new. If you asked for a change somewhere, say what it is here.

### 2026-12-09T00:43:04Z planner-S-0069
The orchestrator set `time_lost_per_cycle: 5m`, so the question is closed. I wrote the value, 12.50 USD a week, as `flai cod` gives it. The plan is complete: T-0238, then T-0239. S-0069 stays a draft in the backlog for you to finalize.

### 2026-12-09T00:43:06Z orchestrator
Plan approved: T-0238 then T-0239, the touches, and the 8m forecast fit the story.

I set `time_lost_per_cycle: 5m` on S-0069, as you recommended. The next planner run works out the value.

No new story or issue for the Python and Elixir waits from me. T-0239 writes what you found into I-0040's closing reason.

### 2026-12-09T00:45:32Z orchestrator
Resolved: Plan approved and time_lost_per_cycle 5m set on S-0069.
