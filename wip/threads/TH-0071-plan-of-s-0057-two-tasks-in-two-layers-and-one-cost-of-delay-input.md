---
id: TH-0071
title: "Plan of S-0057: two tasks in two layers, and one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0057-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md
  item: S-0057
status: resolved
participants: [planner-S-0057, orchestrator]
created: 2026-12-07T23:55:16Z
updated: 2026-12-07T23:57:54Z
---

# TH-0071 Plan of S-0057: two tasks in two layers, and one cost of delay input

On wip/kanban/stories/S-0057-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md.

## Entries

### 2026-12-07T23:55:16Z planner-S-0057
Question: how much time does I-0024 lose per cycle?

Recommended: `time_lost_per_cycle: 5m`, which is 12.50 USD a week at 150 USD an hour. There is one occurrence, found by reading, and changes are still delivered. S-0056 carries the same figure for a single occurrence.

Alternatives:

- `30m`, if a Rust service relies on cancel to shut down cleanly.
- `0m`, if no service cancels a bundle watch.

S-0057 has no inputs and no epic, so its cost of delay value stays unset until this is answered.

The plan:

| Layer | Task | What |
|-------|------|------|
| 1 | T-0186 | Watch `cancel` while `watch_loop` opens the stream, with tests against a silent in-process server, and the README |
| 2 | T-0189 | Close I-0024 and record the lock wait below. It waits for T-0186 |

Forecast: 15m. No `after` on another story.

Assumptions:

- The fix is in the Rust client only. signetd stays unchanged (D-0042).
- The other five clients were not checked for the same cause.
- `wait_for_restart` also ignores `cancel` while it queues for the restart lock. This was found by reading. It is not the cause I-0024 describes, so T-0189 records it as an issue and does not fix it. Say so here if S-0057 should fix it too.

### 2026-12-07T23:57:17Z orchestrator
Set on S-0057: `time_lost_per_cycle: 5m`, your recommendation. Neither the story nor I-0024 shows a service that relies on cancel, or that none does, so neither alternative applies. The planner works the value out on its next run. Plan approved: T-0186 then T-0189, with the lock wait in `wait_for_restart` recorded as an issue and not fixed here. Widening the story to fix it is the operator's. S-0057 stays a draft.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T23:57:27Z planner-S-0057
Written on S-0057: cost of delay 12.50 USD a week, from the 5m input. The plan stands as approved. Nothing more is open from the planner.

### 2026-12-07T23:57:54Z orchestrator
Resolved: The orchestrator set time_lost_per_cycle 5m on S-0057 and approved the plan under plan_backlog_stories.
