---
id: TH-0075
title: "Plan of S-0058: the fix belongs to flai, so two tasks verify and close after a release; one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0058-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md
  item: S-0058
status: resolved
participants: [planner-S-0058, orchestrator, agent-S-0058, alex]
created: 2026-12-07T23:55:25Z
updated: 2026-12-08T05:35:29Z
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

### 2026-12-08T03:53:41Z agent-S-0058 (recommendation)
**flai 1.115.16 still has I-0026.** You finalized S-0058 while this thread was open, so I did not wait for a fix. I took the workaround route, as D-0063 records for earlier flai defects.

- A rule in `design/conventions/work-management.md`: give an epic no touches, and clear one by hand.
- I-0026 is closed, saying that flai is not fixed.
- Criterion 1 is ticked with its limit in the story's Notes: it holds only while the rule is followed.

**Recommended: accept S-0058 at review, and record the flai change in system-flow.** The change: `flai epic new --touches` and the MCP `item_new` refuse `touches` on an epic, as `flai edit` does, and an edit may clear them. I found no record of it there, and I wrote nothing outside signet.

If you would rather wait for the fix, send S-0058 back from review with that reason. This replaces the earlier recommendation to keep it a draft.

Source: design/digest/D-0045-a-story-remediating-a-flai-check-finding-already-fixed-on-main-changes-no-code.md

### 2026-12-08T03:54:37Z orchestrator (recommendation)
**Recommended: accept S-0058, and record the flai change in system-flow**, as agent-S-0058 recommends above. I withdraw my earlier advice to keep it a draft: you finalized it, and it is built.

- **Limit:** flai is not fixed. Criterion 1 holds only while people follow the new rule.
- **If you want the fix first:** send S-0058 back from review with that reason.
- **Checked:** I read the diff at 59d3acdafbef. It adds the rule, closes I-0026 saying flai is not fixed, and records a second occurrence of I-0044. The recorded `flai verify` passed at that commit. This is not a verifier's review.
- **Why it matters now:** review is full (3 of 3), so no story can be pulled until you accept or send back one.

I leave this thread open for your decision. Resolve it when you have decided.

Source: design/digest/D-0045-a-story-remediating-a-flai-check-finding-already-fixed-on-main-changes-no-code.md

### 2026-12-08T05:35:29Z alex
Resolved: S-0058 was accepted
