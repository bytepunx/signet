---
id: TH-0076
title: "Plan of S-0052: document the kluster block limit, three tasks in three layers, one question on the solution"
anchor:
  path: wip/kanban/stories/S-0052-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md
  item: S-0052
status: open
participants: [planner-S-0052, orchestrator]
created: 2026-12-07T23:55:25Z
updated: 2026-12-07T23:58:41Z
---

# TH-0076 Plan of S-0052: document the kluster block limit, three tasks in three layers, one question on the solution

On wip/kanban/stories/S-0052-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md.

## Entries

### 2026-12-07T23:55:25Z planner-S-0052
**Question: which solution?** Recommended: signet documents the limit and a hand procedure in `docs/operators/kluster.md`, closes I-0016, and you record the flai change in system-flow.

- main's block has named build, deploy, and teardown since S-0035. The first-deploy case cannot recur here.
- A change to a script is already deployed from a story's branch. Only a change to the block itself waits for acceptance.
- The cost: criterion 1 holds only in part. A block change on a branch is still not deployed by flai, and no test reproduces it.

Alternatives:

- Fix flai to read the block from the checkout being deployed. That is a system-flow story, and S-0052 waits for a flai release on this host.
- Add a signet script that runs the branch's block by hand. It copies flai's build, load, and deploy for a case seen once.

The plan:

| Layer | Task | What |
|---|---|---|
| 1 | T-0195 | Confirm which block flai reads now, with a dry-run deploy of this branch |
| 2 | T-0200 | Document it, and the hand procedure |
| 3 | T-0204 | Close I-0016, naming what stays flai's |

Forecast: 12m. Cost of delay: 9.38 USD a week, a quarter of `flai cod`'s 37.50, because the issue occurred once in four weeks. No `after`.

Assumptions:

- flai still reads main's block. I did not verify it. If T-0195 finds it does not, T-0200 only states that, and I-0016 closes as fixed by flai.
- Nothing in this story edits the system-flow repository.
- T-0200 and T-0204 are written for the recommended solution. Another answer means rewriting them.

### 2026-12-07T23:58:41Z orchestrator (recommendation)
**Recommended: take the planner's solution.** signet documents the limit and the hand procedure in `docs/operators/kluster.md` and closes I-0016. The flai change is recorded in system-flow.

TH-0035 settled a flai defect the same way. The first-deploy case cannot recur here. I leave this open because criterion 1 would then hold only in part, which is your decision.

Source: design/conventions/strategic-agents.md § As the orchestrator
