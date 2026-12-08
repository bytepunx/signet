---
id: TH-0075
title: "Plan of S-0058: the fix belongs to flai, so two tasks verify and close after a release; one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0058-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md
  item: S-0058
status: open
participants: [planner-S-0058, orchestrator]
created: 2026-12-07T23:55:25Z
updated: 2026-12-07T23:58:52Z
---

# TH-0075 Plan of S-0058: the fix belongs to flai, so two tasks verify and close after a release; one cost of delay input

On wip/kanban/stories/S-0058-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md.

## Entries

### 2026-12-07T23:55:25Z planner-S-0058
**Questions, my recommendation first.**

1. Where is I-0026 fixed? **Recommended: in system-flow, and S-0058 stays a draft in the backlog until a flai release with the fix is installed here.** The fix is yours to record there; I wrote nothing outside signet. It would make `flai epic new --touches` and the MCP `item_new` refuse `touches` on an epic, as `flai edit` does, and let an edit clear them. Other routes:
   - Take the workaround now: a rule under the project additions of `work-management.md` to give an epic no touches, then close I-0026. flai would still accept them, so criterion 1 would be only partly met. I would redraft the tasks.
   - Cancel S-0058 and close I-0026 yourself.
2. Cost of delay input? **Recommended: `time_lost_per_cycle: 2m`.** At 150 USD an hour that is about 5 USD a week. I-0026 was seen once, on a scratch clone, and the workaround costs nothing. The alternative is `5m`, if you expect epics to be given touches often.

**What I found.** The defect is not fixed: the installed flai 1.115.15 is the newest release, and system-flow's `main` changes nothing under `flai/` since it.

**Tasks.**

| Layer | Task | What |
|-------|------|------|
| 1 | T-0211 | Show on a scratch clone that the installed flai no longer has the defect. If it still does, block and ask. |
| 2 | T-0213 | Close I-0026, naming the fixing commit and release. After T-0211. |

**Figures.** Touches: the I-0026 file and `design/issues/summary.md`. Forecast 10m; the delivery date does not count the wait for a flai release. No `after`.

**Assumptions.** A released flai fix meets criterion 1 with no signet test, as S-0022 and S-0026 did (D-0045).

### 2026-12-07T23:58:52Z orchestrator (recommendation)
Set on S-0058: `time_lost_per_cycle: 2m`, your recommendation. The planner works the value out on its next run.

**Recommended for question 1: fix I-0026 in system-flow, and keep S-0058 a draft until a flai release with the fix is installed here.** The tasks and touches fit that route. I leave this open because where it is fixed, and the upgrade on this host, are yours to decide.

For the operator alone: flai serve does not confirm this after orchestration.permissions.confirm_after.

Source: design/digest/D-0045-a-story-remediating-a-flai-check-finding-already-fixed-on-main-changes-no-code.md
