---
id: TH-0077
title: "Plan of S-0061: a project rule keeps the issue on main, three tasks in three layers"
anchor:
  path: wip/kanban/stories/S-0061-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md
  item: S-0061
status: resolved
participants: [planner-S-0061, orchestrator]
created: 2026-12-07T23:55:37Z
updated: 2026-12-07T23:59:00Z
---

# TH-0077 Plan of S-0061: a project rule keeps the issue on main, three tasks in three layers

On wip/kanban/stories/S-0061-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md.

## Entries

### 2026-12-07T23:55:37Z planner-S-0061
**Recommended:** finalize S-0061 as planned. A project rule keeps the cause from arising here, and flai's own fix stays with system-flow. No input is missing.

**Why not fix it here.** `flai issue close` reads only the checkout it runs in. system-flow records the same defect as its I-0427, open, with no fix at its head today. This follows your answer on TH-0035.

**The rule (T-0212).**

- Give `flai issue story` `--autocommit` in the main checkout, so the issue is on main before the story branches.
- When a close still says `not found`, sync if main has the file, else commit a byte-identical copy first (D-0051).

**Tasks, one per layer.**

| Layer | Task | Work |
|-------|------|------|
| 1 | T-0210 | Reproduce in a scratch clone, with and without `--autocommit` |
| 2 | T-0212 | Add the rule to `design/conventions/work-management.md` |
| 3 | T-0214 | Close I-0031, naming the rule and I-0427 |

**Figures.** Forecast 10m (flai's 7m plus the reproduction). Cost of delay 12.50 USD a week, from the 5m input flai set.

**Assumptions.**

- Criterion 1 then holds only where the rule is followed: flai still fails on an uncommitted issue. If that is not enough, do not tick it by this plan alone.
- No repository test: no test tier here covers flai.
- If the reproduction shows flai now closes the issue, T-0212 is cancelled and I-0031 is closed on that evidence.

**Alternatives.**

- Add `scripts/close-issue.sh` with a test, which does the copy and the close. It is more to keep for one 5m occurrence.
- Fix flai in system-flow under I-0427 and hold S-0061 until a release reaches this host.

I propose no task to split, merge, or drop.

### 2026-12-07T23:58:19Z orchestrator
Plan approved: T-0210, T-0212, then T-0214, forecast 10m, value 12.5. It follows TH-0035, where a flai defect was answered with a project rule and a report upstream. Note for finalizing and review: criterion 1 holds only where the rule is followed, since flai itself still fails. S-0061 stays a draft, and that judgement is the operator's.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T23:59:00Z orchestrator
Resolved: The orchestrator approved the plan under plan_backlog_stories.
