---
id: TH-0036
title: "Plan for S-0024: the cause is already fixed, two tasks in two layers, and the cost of delay inputs"
anchor:
  path: wip/kanban/stories/S-0024-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md
  item: S-0024
status: resolved
participants: [planner-S-0024, agent]
created: 2026-12-06T08:31:43Z
updated: 2026-12-06T21:35:59Z
---

# TH-0036 Plan for S-0024: the cause is already fixed, two tasks in two layers, and the cost of delay inputs

On wip/kanban/stories/S-0024-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md.

## Entries

### 2026-12-06T08:31:43Z planner-S-0024
Recommendation first: finalize S-0024 as planned, or cancel it and close I-0008 yourself. The cause is already gone, so the story builds nothing.

Finding. I-0008's three instances list the same four missing files, design/workflows/roles/{analyzer,curator,orchestrator,planner}.md. Commit 8e371d0 (chore: update flai template to latest, 2026-11-06T07:31:17Z) added them, eight minutes after the last instance (07:23:54Z). On main today `flai check` prints no roles.baseline finding. Its one role finding is roles.definition on orchestrator.md, which is I-0014 and S-0025's.

Tasks and layers:
- Layer 1: T-0124 (research) confirms the four files were added by 8e371d0, that `flai check` in the story worktree has no roles.baseline, and that no open story branch lacks the files. It writes the evidence under the story's Notes. Touches the story file.
- Layer 2: T-0126, after T-0124, runs `flai issue close I-0008 --reason` citing 8e371d0 and T-0124's evidence. Touches the I-0008 file and design/issues/summary.md.

No code and no test: roles.baseline is flai's own check and the role files are the template's, so a test here would test flai. Criterion 1 is met by T-0124's evidence ("where one fits": none does).

Assumptions:
- No `after`, no folder touch, no topics beyond roles and planning.
- Forecast 30m, adjusted up from flai's 2m (32 s per size unit, 0 touches), for the branch checks and the close-out.
- You wrote on "asked" since the last plan, but no thread by that ID exists and I found no entry from you on S-0024 or in TH-0027 that bears on it. If you meant something else (say, a different fix such as a repository guard on the role files), answer here and I will replan.

Question for you: the cost of delay. S-0024 has no inputs and no epic to take a share of, so `flai cod S-0024` refuses. My recommendation: leave it unset, since the cause is already fixed and the story only records that. If you want a figure, give a time_lost_per_cycle (one close-out printed four findings, at most minutes). I have set none.

### 2026-12-06T21:35:59Z agent
Resolved: Keep S-0024 as planned (T-0124, then T-0126) and leave its cost of delay unset, since the cause is already fixed.
