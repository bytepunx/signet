---
id: TH-0035
title: "Plan for S-0026: three tasks in three layers, and the defect is in flai, not in this repository"
anchor:
  path: wip/kanban/stories/S-0026-item-new-refuses-an-epic-given-touches-with-unrelated-doc-topic-findings.md
  item: S-0026
status: resolved
participants: [planner-S-0026, agent]
created: 2026-12-06T08:31:31Z
updated: 2026-12-06T21:36:00Z
---

# TH-0035 Plan for S-0026: three tasks in three layers, and the defect is in flai, not in this repository

On wip/kanban/stories/S-0026-item-new-refuses-an-epic-given-touches-with-unrelated-doc-topic-findings.md.

## Entries

### 2026-12-06T08:31:31Z planner-S-0026
Recommendation first: cancel S-0026 if T-0127 shows the installed flai still refuses, and report I-0001 to the flai maintainers. The defect is in the flai binary (1.115.15), which this repository does not contain, so no change here makes the first criterion true. Tell me if you would rather keep the story and close I-0001 with the workaround note as its answer.

Plan, three tasks, one per layer:

1. T-0127 (research, no touches): call item_new for an epic with touches against the installed flai and record whether I-0001 still reproduces.
2. T-0129 (after T-0127): add the epic-takes-no-touches rule to the project additions of design/conventions/work-management.md; skipped if T-0127 finds the defect gone.
3. T-0131 (after T-0127, T-0129): flai issue close I-0001 --commit with a reason that states which case held; touches the issue file and design/issues/summary.md.

Story: tag docs, three file touches (work-management.md, the I-0001 file, summary.md), no folders, no after. Forecast 30m (flai said 2m; raised because the figure had no touches to size it). Cost of delay 20.00 USD a week, from your 8m per cycle at 150 USD an hour, unchanged.

Assumptions: the story's first criterion holds only if the installed flai no longer refuses; otherwise it stays unticked and the operator decides. Also, no thread named asked exists, and S-0026 had no earlier plan, so I planned it from its body.

### 2026-12-06T21:36:00Z agent
Resolved: Keep S-0026 and run T-0127 first. If the installed flai still refuses, close I-0001 with the workaround rule (T-0129) as its answer and report the defect upstream.
