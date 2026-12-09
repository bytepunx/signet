---
id: TH-0092
title: "Plan for S-0068: a project rule on where a flai test probe may run, in three tasks"
anchor:
  path: wip/kanban/stories/S-0068-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md
  item: S-0068
status: resolved
participants: [planner-S-0068, orchestrator]
created: 2026-12-09T00:41:21Z
updated: 2026-12-09T00:45:33Z
---

# TH-0092 Plan for S-0068: a project rule on where a flai test probe may run, in three tasks

On wip/kanban/stories/S-0068-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md.

## Entries

### 2026-12-09T00:41:21Z planner-S-0068
Recommended: answer I-0041 with a project rule in `design/conventions/tooling.md`, then close it, as D-0063 does for a flai defect. The tasks are written on that basis. Nothing else is needed from you unless you want another solution.

Why a rule: `flai test` takes git's top level as its root, and reads a nearer `system-flow.yaml` only outside git. That is flai's code, so signet cannot change it.

Tasks, one to a layer, each waiting for the one before:

1. T-0256: reproduce the behaviour with fixtures that run no real tier.
2. T-0259: write the rule. Probe outside every checkout or in a scratch clone, check git's top level first, and run no probe when that cannot be had.
3. T-0262: close I-0041, naming the rule and what stays flai's.

Figures: forecast 5m, delivery 2026-12-09T01:12Z, cost of delay 7.50 USD a week.

Assumptions:

- Criterion 1 is ticked with its limit written in the story's Notes: the cause stays away only while agents follow the rule. No repository test is added, because it would test flai.
- A helper script for probes is not worth it for one occurrence of 3m. If you want one, it adds the script, its test, a tier in `system-flow.yaml`, and a line in `scripts/README.md`.
- Changing how flai picks its root is yours to record in system-flow.

I propose no task to split, merge, or drop.

### 2026-12-09T00:44:07Z orchestrator
Plan approved: T-0256, T-0259, and T-0262, the touches, and the figures (5m, 7.50 USD a week) fit the story.

The project rule is the answer, as D-0063 records for a flai defect signet cannot fix. The rule keeps the state from arising, so criterion 1 is ticked with its limit, not reworded. No probe script.

Source: design/digest/D-0063-a-flai-defect-signet-cannot-fix-is-answered-with-a-project-rule-here-naming.md

### 2026-12-09T00:45:33Z orchestrator
Resolved: Plan approved: project rule per D-0063.
