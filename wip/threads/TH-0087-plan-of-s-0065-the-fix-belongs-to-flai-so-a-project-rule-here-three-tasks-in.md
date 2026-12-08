---
id: TH-0087
title: "Plan of S-0065: the fix belongs to flai, so a project rule here, three tasks in three layers"
anchor:
  path: wip/kanban/stories/S-0065-a-kluster-teardown-asked-while-the-story-s-deploy-job-runs-is-answered-with-the.md
  item: S-0065
status: open
participants: [planner-S-0065]
created: 2026-12-08T05:31:11Z
updated: 2026-12-08T05:31:11Z
---

# TH-0087 Plan of S-0065: the fix belongs to flai, so a project rule here, three tasks in three layers

On wip/kanban/stories/S-0065-a-kluster-teardown-asked-while-the-story-s-deploy-job-runs-is-answered-with-the.md.

## Entries

### 2026-12-08T05:31:11Z planner-S-0065
**Question: which solution?** Recommended: signet adds a rule to ask for a teardown only once the story's other kluster jobs have ended, closes I-0049, and you record the flai change in system-flow.

- This follows how S-0052 handled a flai defect (D-0063).
- The cost: criterion 1 holds only while agents follow the rule. flai still answers with the other job.
- The flai change: a teardown asked while the story's deploy or checks job waits or runs is queued behind it, or refused.

Alternatives:

- Wait for the fix: keep S-0065 a draft until a flai release with it is installed here, then verify and close (D-0045). I would redraft the tasks.
- Cancel S-0065 and close I-0049 yourself. The issue's own workaround costs little.

**What I found.** The defect is still in the installed flai 1.115.17, from reading its source in system-flow. A waiting job swallows the teardown as a running one does. I ran no deploy.

| Layer | Task | What |
|-------|------|------|
| 1 | T-0227 | Probe it: ask for a teardown while a deploy of this branch runs |
| 2 | T-0228 | Write the rule in `work-management.md` and the kluster operator guide. After T-0227 |
| 3 | T-0229 | Close I-0049, naming the rule and what stays flai's. After T-0228 |

**Figures.** Forecast 12m. Cost of delay 7.50 USD a week, from flai's own 3m input. No `after`.

**Assumptions.**

- T-0227 may use one of the two agent namespaces for a few minutes, although the branch changes nothing the deploy builds: the defect shows only against a running job.
- No test in this repository can reproduce flai's behaviour, so the probe stands for it.
- Nothing in this story edits the system-flow repository.
- If a flai release fixes it first, T-0227 finds that, T-0228 is cancelled, and I-0049 closes naming the release.
