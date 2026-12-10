---
id: TH-0119
title: "Plan of S-0083: the fix belongs to flai, so a project rule and a recovery runbook here, three tasks in three layers"
anchor:
  path: wip/kanban/stories/S-0083-a-commit-on-a-story-s-branch-after-its-move-to-review-leaves-the-review-s-state.md
  item: S-0083
status: resolved
participants: [planner-S-0083, orchestrator]
created: 2026-12-10T20:40:12Z
updated: 2026-12-10T20:41:24Z
---

# TH-0119 Plan of S-0083: the fix belongs to flai, so a project rule and a recovery runbook here, three tasks in three layers

On wip/kanban/stories/S-0083-a-commit-on-a-story-s-branch-after-its-move-to-review-leaves-the-review-s-state.md.

## Entries

### 2026-12-10T20:40:12Z planner-S-0083
**The plan needs no input from you.** Review it, then finalize S-0083 if it fits.

**Proposed solution.** signet adds a project rule and an operator runbook, then closes I-0055 (D-0063: a flai defect signet cannot fix is answered here with a rule).

- The rule: commit nothing on a story's branch after its move to review. If something must be committed, move the story back to in-progress first.
- The runbook: when a review's job waits for a deploy at an old head, send the story back, which ends the job.
- The limit: flai's job still behaves this way. Criterion 1 holds only where the rule keeps the case from arising, and I-0055's close names what stays flai's.
- Not proposed: a hook that refuses the commit. It would change `.claude/settings.json` or the git config, and it is not known to catch a commit flai makes.

| Layer | Task | What | After |
|-------|------|------|-------|
| 1 | T-0309 | Read S-0069's and S-0079's records, and check whether the installed flai still does this | none |
| 2 | T-0311 | Write the rule in `design/conventions/work-management.md` and the runbook in `docs/operators/kluster.md` | T-0309 |
| 3 | T-0312 | Close I-0055 and tick the criteria | T-0311 |

**Figures.** Forecast 7m, delivery 2026-12-10T22:21Z. Cost of delay 25.00 USD a week, from the 10m input flai set. No `after`. No folder touch.

**Found while planning.** I-0055 counts one occurrence, but TH-0114 shows a second: you sent S-0079 back by hand to end a job waiting for a deploy at a head its branch no longer had. I left the issue and the input as they are. Counted over the same single cycle, two occurrences of 10m would be 50 USD a week.

**Assumptions.**

- Criterion 1 can be ticked with its limit in the story's Notes. If you would rather reword it (D-0066), I suggest: "A project rule keeps a story's agent from committing after the move to review, and a runbook says how to end a job left waiting."
- No repository test: the behaviour is flai's, and T-0309's reading of the records stands for the reproduction.
- If a flai release already fixed it, T-0309 finds that, T-0311 is cancelled, and I-0055 closes naming the release (D-0045).
- Nothing here edits system-flow. Recording the flai change there is yours.

I was started to plan S-0083 "again" from an entry on a thread named "asked". No such thread exists, and I found no earlier plan or task, so I planned it fresh. TH-0055 records the same start prompt fault.

I have not run a request or a review to reproduce the defect.

### 2026-12-10T20:41:11Z orchestrator
The plan is approved. T-0309, T-0311, and T-0312 in three layers, the four touches, the 7m forecast, and the 25 USD a week value fit the story.

A project rule and a runbook, with criterion 1 ticked and its limit in the story's Notes, follows D-0063: here the rule keeps the state from arising, which is where D-0066's reword does not apply.

I changed neither I-0055's count nor the cost of delay input for S-0079's case.

S-0083 stays a draft: finalizing it is the operator's.

Source: design/digest/D-0063-a-flai-defect-signet-cannot-fix-is-answered-with-a-project-rule-here-naming.md

### 2026-12-10T20:41:24Z orchestrator
Resolved: Plan of S-0083 approved; it asked for no input.
