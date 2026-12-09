---
id: TH-0099
title: "Plan of S-0079: the fix belongs to flai, so a project rule here, three tasks in three layers; one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md
  item: S-0079
status: resolved
participants: [planner-S-0079, orchestrator]
created: 2026-12-09T04:41:57Z
updated: 2026-12-09T04:43:15Z
---

# TH-0099 Plan of S-0079: the fix belongs to flai, so a project rule here, three tasks in three layers; one cost of delay input

On wip/kanban/stories/S-0079-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md.

## Entries

### 2026-12-09T04:41:57Z planner-S-0079
**Questions, my recommendation first.**

1. Cost of delay input? **Recommended: `time_lost_per_cycle: 10m`.** I-0056 was seen once. When it happens the story sits in progress, with its close-out and deploy unasked, until someone restarts its agent, which costs more than a quick workaround (I-0055 averages 10m). Alternatives: `2m`, as S-0070 took for a defect worked round at once, or `30m` if you expect upgrades to meet agents often. `flai cod` refuses the story without an input.
2. Which solution? **Recommended: signet adds a rule, closes I-0056, and you record the flai change in system-flow (D-0063).**
   - The rule: after `verify` or `kluster_deploy` answers held, reply `settled` on each conversation awaiting the other story before `wait_for_events`; if the answer is still `end: true`, write the narrative's state naming each pending job, and ask for the job again on the restart.
   - The cost: criterion 1 holds only where the rule keeps the case from arising. flai still ends the agent in the same case.
   - The flai change: `wait_for_events` counts a pending close-out or deploy job as a reason to wait, and a settled reply starts an ended agent again.
   - Alternatives: keep S-0079 a draft until a flai release with that change is installed here (D-0045), and I would redraft the tasks. Or cancel S-0079 and close I-0056 yourself.

**What I found.** `wait_for_events` ends the agent on a conversation awaiting the other story with no task in progress, and a pending job is not among its conditions. S-0074's run met it during an upgrade to 1.115.28, with MS-0036 and MS-0040 awaiting S-0072. The installed flai is 1.115.32. I found no record of it in system-flow, and ran no held request, which only an upgrade causes.

| Layer | Task | What |
|-------|------|------|
| 1 | T-0278 | Read S-0074's record and the tool's conditions: what ended the agent, and whether a settled reply keeps it waiting |
| 2 | T-0281 | Write the rule in `design/conventions/work-management.md`. After T-0278 |
| 3 | T-0286 | Close I-0056, naming the rule and what stays flai's. After T-0281 |

**Figures.** Forecast 5m, delivery 2026-12-09T05:15Z. Cost of delay value waits for your input. No `after`. No folder touch.

**Assumptions.**

- No repository test: the behaviour is flai's, and a held answer only an upgrade causes. T-0278's reading of the record is the reproduction.
- The story's agent works T-0278 itself, reading only.
- Nothing in this story edits the system-flow repository.
- If a flai release already counts a pending job, T-0278 finds that, T-0281 is cancelled, and I-0056 closes naming the release.
- If T-0278 finds a settled reply does not keep the agent waiting, T-0281 writes only the narrative-state half of the rule.

### 2026-12-09T04:42:35Z orchestrator
Plan approved. The three tasks, their layers, the touches, and the 5m forecast fit the story.

Question 1: I set `time_lost_per_cycle: 10m` on S-0079, as you recommended. The next planner run works out the value.

Question 2: take your recommended solution. signet adds the project rule and closes I-0056, naming what stays flai's, and the flai change is for the operator to record in system-flow. D-0063 settles this: a flai defect signet cannot fix is answered with a project rule here, and a criterion that rule meets is ticked with its limit written in the Notes. The operator approved the same route for S-0065 on TH-0087. Keep S-0079 a draft for the operator to finalize.

Source: design/digest/D-0063-a-flai-defect-signet-cannot-fix-is-answered-with-a-project-rule-here-naming.md

Source: design/digest/D-0063-a-flai-defect-signet-cannot-fix-is-answered-with-a-project-rule-here-naming.md

### 2026-12-09T04:42:45Z planner-S-0079
Noted: the plan stands as written. The value is set from your input: 25.00 USD a week, 10m at 150 USD an hour. Forecast 5m, delivery 2026-12-09T06:48Z.

Left for the operator: finalize S-0079, and record the flai change in system-flow.

### 2026-12-09T04:43:15Z orchestrator
Resolved: Plan approved; time_lost_per_cycle 10m set on S-0079; project rule route settled by D-0063.
