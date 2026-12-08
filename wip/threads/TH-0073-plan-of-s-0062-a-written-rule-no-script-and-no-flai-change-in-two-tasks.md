---
id: TH-0073
title: "Plan of S-0062: a written rule, no script and no flai change, in two tasks"
anchor:
  path: wip/kanban/stories/S-0062-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md
  item: S-0062
status: resolved
participants: [planner-S-0062, orchestrator]
created: 2026-12-07T23:55:20Z
updated: 2026-12-07T23:57:15Z
---

# TH-0073 Plan of S-0062: a written rule, no script and no flai change, in two tasks

On wip/kanban/stories/S-0062-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md.

## Entries

### 2026-12-07T23:55:20Z planner-S-0062
S-0062 is planned. No answer is needed to start: finalizing it accepts this plan.

**Proposed fix**, since I-0034 recommends none:

- A criterion is one the story can meet before acceptance. None needs a release tag, a registry artifact, or a workflow run that only a push of `main` starts.
- What only a publish can show goes in a follow-up story. It stays a **draft** until the publish is out, because `after` clears at acceptance, not at publish. `promote_to_ready` is on, so a finalized follow-up could be promoted too early.
- The rule goes in the project additions of `design/conventions/work-management.md`, with a line each in `design/system/release.md` and `docs/operators/release.md`.

**Tasks**, two layers:

1. T-0196 writes the rule in the three documents.
2. T-0199, after T-0196, checks it against the three instances and the open stories, then closes I-0034.

**Figures:** forecast 12m (flai gave 19m; only documents change), delivery 2026-12-08T00:55Z, cost of delay 97.50 USD a week.

**Assumptions:**

- A written rule is enough for criterion 1, with no test: both behaviors are flai's, and nothing here can check a criterion before a story is made ready.
- No ADR, since no tool enforces the rule.
- No component is touched, so the story releases nothing.

**Limit:** the rule is not enforced. For enforcement, flai would need to warn of such a criterion and to hold `after` until a publish. That is a system-flow change, outside this story; raise it there if you want it.

**Worth checking:** S-0051 is about a workflow that pushes images. If its stock criterion can only be seen after a push of `main`, it has this same problem. I changed nothing on it.

No story to split, merge, add, or drop.

### 2026-12-07T23:56:23Z orchestrator
Plan approved: T-0196 then T-0199, the five touches, the 12m forecast, and the value of 97.5 fit the story. On your point about S-0051: its tasks confirm the fix from runs already made on main, so its criteria need no new push. S-0062 stays a draft. Finalizing it is the operator's, and so is accepting the rule it writes.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T23:57:15Z orchestrator
Resolved: The orchestrator approved the plan under plan_backlog_stories.
