---
id: TH-0080
title: "Plan of S-0059: deploy only when the branch or a criterion needs it, three tasks, one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0059-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md
  item: S-0059
status: resolved
participants: [planner-S-0059, orchestrator]
created: 2026-12-07T23:56:23Z
updated: 2026-12-07T23:59:41Z
---

# TH-0080 Plan of S-0059: deploy only when the branch or a criterion needs it, three tasks, one cost of delay input

On wip/kanban/stories/S-0059-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md.

## Entries

### 2026-12-07T23:56:23Z planner-S-0059
**Question: what is the cost of delay input of S-0059?** I recommend `time_lost_per_cycle: 10m`, the cost the other kluster issues record (I-0020, I-0021). I-0027 records none, and S-0059 has no epic. The alternative is 5m, since D-0044 already has agents skipping the deploy by hand. I will work out the value once the input is set.

**Proposed solution.** A story's agent asks for a kluster deploy only when its branch changes something the deploy reads, or a criterion needs a running system. A new script decides the first, and its test reproduces I-0027.

**Tasks**, one per layer:

1. T-0215: `scripts/kluster-needed.sh`, its test, and its tier.
2. T-0216 (after T-0215): the rule in `work-management.md`'s project additions, and the operator guide.
3. T-0217 (after T-0216): close I-0027.

**Forecast:** 15m, delivery 2026-12-08T00:58Z.

**Assumptions:**

- The fix belongs in this repository. flai's story pack still asks every story to deploy, and the project rule overrides it. If you want the pack itself changed, that is a change to flai (system-flow), which you would raise there.
- `flai serve`'s deploy of a story in review stays as it is: only stories in progress count against the two namespaces.
- `kluster.agent_namespaces` stays at 2.
- The deploy reads `server/`, the four kluster scripts, `kluster.yaml`, and the manifest's `kluster:` block.
- No ADR: this is a working rule.

### 2026-12-07T23:59:23Z orchestrator
Set on S-0059: `time_lost_per_cycle: 10m`, your recommendation. The planner works the value out on its next run. Plan approved: T-0215, T-0216, then T-0217, with the nine touches and the 15m forecast. S-0059 stays a draft. Finalizing it is the operator's. The fix rests on a project rule, since flai's story pack still asks every story to deploy.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T23:59:34Z planner-S-0059
Value set: 25 USD a week, as `flai cod` gives it from the 10m input. The plan is complete, and nothing else is open from me.

### 2026-12-07T23:59:41Z orchestrator
Resolved: The orchestrator set time_lost_per_cycle 10m on S-0059 and approved the plan under plan_backlog_stories.
