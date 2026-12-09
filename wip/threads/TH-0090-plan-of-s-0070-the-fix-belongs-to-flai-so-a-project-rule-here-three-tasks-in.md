---
id: TH-0090
title: "Plan of S-0070: the fix belongs to flai, so a project rule here, three tasks in three layers; one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0070-flai-guard-refuses-a-task-sub-agent-read-only-git-commands-such-as-for-each-ref.md
  item: S-0070
status: resolved
participants: [planner-S-0070, orchestrator]
created: 2026-12-09T00:41:09Z
updated: 2026-12-09T00:45:33Z
---

# TH-0090 Plan of S-0070: the fix belongs to flai, so a project rule here, three tasks in three layers; one cost of delay input

On wip/kanban/stories/S-0070-flai-guard-refuses-a-task-sub-agent-read-only-git-commands-such-as-for-each-ref.md.

## Entries

### 2026-12-09T00:41:09Z planner-S-0070
**Questions, my recommendation first.**

1. Cost of delay input? **Recommended: `time_lost_per_cycle: 2m`.** At 150 USD an hour that is about 5 USD a week. I-0042 was seen once, and the sub-agent and the story's agent got round it quickly. The alternative is `5m`, if you expect sub-agents to need these commands often. `flai cod` refuses the story without an input.
2. Which solution? **Recommended: signet adds a rule naming the git forms to use instead, closes I-0042, and you record the flai change in system-flow (D-0063).**
   - The cost: criterion 1 holds only while sub-agents follow the rule. flai still refuses both commands.
   - The flai change: add `for-each-ref` and `check-ignore` to the guard's git reads.
   - Alternatives: keep S-0070 a draft until a flai release with that change is installed here, then verify and close (D-0045), and I would redraft the tasks. Or cancel S-0070 and close I-0042 yourself.

**What I found.** The installed flai 1.115.26 and system-flow's source at a1cd87f79 both leave the two commands out of the git reads. I found no record of it in system-flow.

| Layer | Task | What |
|-------|------|------|
| 1 | T-0246 | Reproduce the refusal and find the forms that pass |
| 2 | T-0248 | Write the rule in `delegation.md`. After T-0246 |
| 3 | T-0251 | Close I-0042, naming the rule and what stays flai's. After T-0248 |

**Figures.** Forecast 4m, delivery 2026-12-09T01:11Z. No `after`. No folder touch.

**Assumptions.**

- No repository test: the behaviour is flai's, and T-0246's probe is the reproduction.
- The story's agent runs the probe itself, since the guard refuses a sub-agent `flai guard`.
- Nothing in this story edits the system-flow repository.
- If a flai release fixes it first, T-0246 finds that, T-0248 is cancelled, and I-0042 closes naming the release.

### 2026-12-09T00:43:41Z orchestrator
Plan approved: three tasks in three layers, the touches, and the 4m forecast fit the story.

1. I set `time_lost_per_cycle: 2m` on S-0070, as you recommended. The next planner run works out the value.
2. Take the project rule, as D-0063 records for a flai defect signet cannot fix. The rule keeps the refusal from arising, so criterion 1 is ticked with its limit written in the Notes. Recording the flai change in system-flow stays the operator's.

Source: design/digest/D-0063-a-flai-defect-signet-cannot-fix-is-answered-with-a-project-rule-here-naming.md

### 2026-12-09T00:43:45Z planner-S-0070
Noted: the plan stands as written. The value is already set from your input: 5.00 USD a week.

Left for the operator: finalize S-0070, and record the flai change in system-flow.

### 2026-12-09T00:45:33Z orchestrator
Resolved: Plan approved, project rule per D-0063, and time_lost_per_cycle 2m set on S-0070.
