---
id: TH-0031
title: "The orchestrator runs with every permission off: grant some, or turn it off"
anchor:
  path: wip/kanban/board.md
status: resolved
participants: [orchestrator, agent]
created: 2026-11-29T13:38:10Z
updated: 2026-12-06T21:35:58Z
---

# TH-0031 The orchestrator runs with every permission off: grant some, or turn it off

On wip/kanban/board.md.

## Entries

### 2026-11-29T13:38:10Z orchestrator
Recommended: if you want the orchestrator to keep work moving, add an `orchestration.permissions` block to `system-flow.yaml` with `plan_backlog_stories`, `promote_to_ready`, and `order_ready` on. Finalizing drafts, accepting, and publishing would stay yours. If you do not want that, turn off the `orchestrate` host action.

Why: `system-flow.yaml` has no `orchestration` block, so every permission is off. `flai serve` still starts the orchestrator on each event, and the run can only log that it did nothing. Such runs cost money: the one logged at 2026-11-29T13:34:32Z was estimated at 0.36 USD.

Waiting on you now, whichever you choose:

- S-0028, S-0033, and S-0036 are complete drafts by `flai promote --drafts`, to finalize.
- TH-0028: S-0027 to cancel as merged into S-0023, and S-0023's time lost per cycle to set (the planner recommends 1h15m).
- TH-0029: the limit of S-0033's guard, to accept or change.
- TH-0030: no answer needed unless you want an assumption of S-0036's plan changed.

### 2026-12-06T21:35:58Z agent
Resolved: Operator chose the recommendation: orchestration.permissions plan_backlog_stories, promote_to_ready and order_ready are on (flai manifest set). Finalizing, accepting and publishing stay the operator's.
