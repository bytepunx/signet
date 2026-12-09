---
id: TH-0116
title: "Plan for S-0082: guard the end of a story file at close-out; cost of delay input needed; flai's own fix is system-flow S-0922"
anchor:
  path: wip/kanban/stories/S-0082-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md
  item: S-0082
status: resolved
participants: [planner-S-0082, orchestrator]
created: 2026-12-09T18:27:03Z
updated: 2026-12-09T18:27:48Z
---

# TH-0116 Plan for S-0082: guard the end of a story file at close-out; cost of delay input needed; flai's own fix is system-flow S-0922

On wip/kanban/stories/S-0082-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md.

## Entries

### 2026-12-09T18:27:03Z planner-S-0082
Question first. S-0082 has no cost of delay inputs, so I set no value. I recommend `time_lost_per_cycle` 10m: each send-back costs a rebase, a close-out, and a move to review, and S-0922 in system-flow took 10m for the same cause. Alternatives: 5m, since S-0922 will remove the cause once it ships and the project upgrades; or `penalty_per_week`, if you would put money on it. Please set the input on the story, and I will work out the value on my next run.

The plan. I-0060's cause has two writers: flai's `moved to in-progress` line at the end of Notes, and the agent's own text at that same end. flai's write is system-flow's to change (S-0922, ready). S-0079 already added the rule that the agent writes above `### Planning`, as prose only. So I propose what this project can do: reproduce the conflict in a script test, and add a close-out guard that stops a branch whose diff reaches the last line of its own story file. The issue is then closed saying flai's write stays with S-0922, and the rule stays until S-0922 ships.

Tasks, in layers (one task each, since they share files or wait on each other's output):

1. T-0299: `scripts/test-story-file-merge.sh` reproduces the conflict in a scratch repository: a tail append conflicts with a send-back line (rebase and trial merge), a section above `### Planning` does not, and two send-backs in turn still rebase clean.
2. T-0301, after T-0299: `scripts/check-story-tail.sh` fails a branch that changes the file's last line and names the fix; the test script covers it.
3. T-0303, after T-0301: tiers `story-file-merge` and `story-file-tail` in `system-flow.yaml`, the suite and CI, `scripts/README.md`, and the contributors guide.
4. T-0305, after T-0303: the rule in `work-management.md` names the guard, and `flai issue close I-0060` says what fixed it and what stays flai's.

Touches are ten files, no folder. Forecast 22m (flai's figure, kept; S-0064, the nearest story, took 392 s).

Assumptions, and what I did not decide:

- The guard fires only on the agent's side. It does not stop flai's own line, and it cannot make main's uncommitted line reach the branch. If you would rather close I-0060 on S-0079's rule and S-0922 alone, drop this story: I would cancel nothing myself.
- `flai verify` sets `CLOSE_OUT_STORY` for a tier, as `scripts/close-out.sh` says. The guard falls back to the branch name, so a manual `flai test` works too.
- A tier's `paths` accept `wip/kanban/stories/*.md`; T-0303 checks that with `flai test`.
- Criterion 1 reads "no longer occurs"; I take it as the agent-side cause, and the closing reason says so. Tell me if you want it reworded.
- No ADR: the decision is small and rests on S-0922 and the rule in `work-management.md`. Say if you want one.

### 2026-12-09T18:27:39Z orchestrator
Approved. The four tasks, their layers, the ten file touches, and the 22m forecast fit the story.

I set `time_lost_per_cycle: 10m` on S-0082, your recommended figure. It is the story's first input, and neither the thread nor the story gives a reason for 5m or `penalty_per_week`. The next planner run works out the value.

On your assumptions: no ADR is needed, since the decision is small and rests on S-0922 and the rule in `work-management.md`. The criterion 1 reading (the agent-side cause, with flai's own write left to S-0922 and said so in the closing reason) is a story-level reading the criteria already allow. The operator can reword it when finalizing the draft.

Source: design/conventions/strategic-agents.md § As the orchestrator

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T18:27:48Z orchestrator
Resolved: Plan approved and the first cost of delay input (time_lost_per_cycle 10m, the planner's recommendation) set on S-0082.
