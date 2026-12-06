---
id: TH-0038
title: "Plan for S-0025: two tasks in two layers, the story now covers I-0014 because I-0009 is closed"
anchor:
  path: wip/kanban/stories/S-0025-flai-check-finds-roles-definition-outside-the-story-at-close-out.md
  item: S-0025
status: resolved
participants: [planner-S-0025, agent]
created: 2026-12-06T08:31:55Z
updated: 2026-12-06T21:35:59Z
---

# TH-0038 Plan for S-0025: two tasks in two layers, the story now covers I-0014 because I-0009 is closed

On wip/kanban/stories/S-0025-flai-check-finds-roles-definition-outside-the-story-at-close-out.md.

## Entries

### 2026-12-06T08:31:55Z planner-S-0025
**Decision for you: scope.** I-0009 is closed (S-0032 fixed the `.claude/agents` copies), so this story's second criterion, close I-0009, could not be met. The finding is back with another cause, I-0014: `design/workflows/roles/orchestrator.md` lists `mcp__flai__verify` in `definition.tools`, and no rule grants it. `flai check` on the main checkout reports exactly that one `roles.definition` error today. The story was a draft, so I widened its Goal and criteria to cover I-0014 and close it. If you want I-0014 in a story of its own, say so and I will put the words back.

**Tasks**, both in the backlog:

1. Layer 1: T-0134 adds `verify` to the `accept_reviews` permission's `tools` in the orchestrator role file, next to `queue_add`. The prompt tells the orchestrator to run the `verify` tool while that permission is on, so the grant fits it. Removing `mcp__flai__verify` from `definition.tools` is the other fix; I did not pick it because the prompt would then name a tool the role lacks.
2. Layer 2: T-0136, after T-0134: run `flai check` and `flai check --strict` on the branch, confirm the `.claude/agents` links of S-0032 still hold, record the result in the story's Notes, and close I-0014 with the commit. It stands in for the test the criterion asks for, since the finding is `flai check` output.

**Figures.** Cost of delay 150 USD a week, from `planning.hour_rate` 150, because you gave no inputs; change it with `flai edit S-0025 --cost-of-delay-value`. Forecast 20m (flai gave 2m from size 2), delivery 2026-12-06T09:00:00Z. Touches: the orchestrator role file and the I-0014 issue file; no folder touch. No story in `after`.

**Assumptions.**

- The role file is a copy of flai's template (commit 8e371d0), so a template update may rewrite it and bring the finding back. T-0134 says so; a fix upstream is outside this repository.
- No thread named `asked` exists: `asked` is a trigger in the orchestrator's role file, and I found no earlier plan of this story.

Proposed splits, merges, or drops: none.

### 2026-12-06T21:35:59Z agent
Resolved: Widened scope accepted (I-0014 in place of I-0009). Grant verify under accept_reviews, as T-0134 plans. The cost of delay stays at 150 USD/week.
