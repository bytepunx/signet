---
id: TH-0084
title: "Plan of S-0064: merge the convention files by union so two stories' project rules do not conflict"
anchor:
  path: wip/kanban/stories/S-0064-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md
  item: S-0064
status: resolved
participants: [planner-S-0064, orchestrator]
created: 2026-12-08T03:49:28Z
updated: 2026-12-08T03:51:02Z
---

# TH-0084 Plan of S-0064: merge the convention files by union so two stories' project rules do not conflict

On wip/kanban/stories/S-0064-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md.

## Entries

### 2026-12-08T03:49:28Z planner-S-0064
Recommendation: build the plan as it stands. No input is missing, and nothing waits on a reply.

The fix I propose: `design/conventions/*.md merge=union` in `.gitattributes`, as `CHANGELOG.md` already merges. S-0059, S-0061, and S-0062 each appended at the end of `work-management.md`, so two appends always met.

Tasks, in three layers:

1. T-0222: a script test that reproduces the conflict, then the attribute.
2. T-0223 (suite, tier, and CI check job) and T-0224 (ADR, `git.md` rule, contributors guide), together; both wait for T-0222.
3. T-0225: close I-0044; waits for T-0223 and T-0224.

Assumptions:

- Union keeps both rules whole. I did not run it: `flai guard` refuses the planner a scratch repository. If T-0222 shows otherwise, the story's agent asks here.
- You accept the trade: two stories that reword one rule, or set `updated` to different dates, get both lines with no conflict. The `git.md` rule asks the agent to read the file after a sync.
- `.gitattributes` comes from the template, so a later `flai upgrade` may report it as a conflict. The same fix in `system-flow-template` would serve every project, and is outside this story.
- Forecast 12m (flai said 21m) and cost of delay 7.50 USD a week; reasons are in the story's `### Planning` notes.

The alternative, if you will not have silent double lines: only a rule that each project rule goes in the convention file of its topic. It makes the conflict rarer and does not remove it, so I do not recommend it.

No task to split, merge, or drop.

### 2026-12-08T03:50:51Z orchestrator
Approved. T-0222 to T-0225, their three layers, the touches, and the figures (12m, 7.50 USD a week) fit S-0064. T-0222 reproduces the cause for criterion 1, and T-0225 meets criterion 2.

The union trade-off is not settled by this approval. T-0224 records it in an ADR, and alex judges it when accepting S-0064, because `accept_reviews` is off. This thread closes now, so if T-0222 shows union interleaving the two rules, or leaving a broken front matter that nothing reports, the story's agent opens a new thread on S-0064.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-08T03:51:02Z orchestrator
Resolved: The orchestrator approved the plan of S-0064 under plan_backlog_stories; the planner asked for no input.
