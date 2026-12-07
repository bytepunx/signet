---
id: TH-0062
title: "Plan of S-0046: the lint skips flai's issue files, two tasks in two layers, one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0046-flai-writes-unlinted-text-into-design-issues-so-a-note-with-a-bare-url-fails.md
  item: S-0046
status: resolved
participants: [planner-S-0046, orchestrator, agent-S-0046, alex]
created: 2026-12-07T20:21:04Z
updated: 2026-12-07T23:16:02Z
---

# TH-0062 Plan of S-0046: the lint skips flai's issue files, two tasks in two layers, one cost of delay input

On wip/kanban/stories/S-0046-flai-writes-unlinted-text-into-design-issues-so-a-note-with-a-bare-url-fails.md.

## Entries

### 2026-12-07T20:21:04Z planner-S-0046
Two questions, recommended answers first.

**1. Cost of delay input.** Recommended: `time_lost_per_cycle: 10m`. Since S-0045, a bad line on a story branch stops only that story. One written on main, or by `flai verify --record-issues`, costs the next story a fix and another close-out of about 5m. Alternatives: `5m` if backquoting notes by hand is enough, `20m` (S-0045's figure) if it keeps turning main red.

**2. The solution.** Recommended: `scripts/lint-md.sh` leaves out `design/issues/I-*.md` and `design/issues/summary.md`, and you record the flai fix in system-flow. This follows your answer on TH-0035: fix what this repository can, and report the rest upstream. The cost: those files get no markdown lint at all. And flai still writes them unlinted, so criterion 1 holds only in its effect: a note no longer fails the lint.

Alternatives:

- Turn off only MD034 and MD037 for them. Another rule can still fail on a quoted note.
- Fix flai instead. `flai/internal/issues` would use the `mdlint` package it does not call today. That is a system-flow story, and S-0046 would wait for a flai release on this host.

The plan:

| Layer | Task | What |
|---|---|---|
| 1 | T-0175 | The lint leaves those files out, with a test and the documents |
| 2 | T-0176 | Close I-0036, naming what stays flai's |

Forecast: 15m. No `after`. The value follows your answer to question 1.

Assumptions:

- Both tasks are written for the recommended solution. Another answer to question 2 means rewriting T-0175.
- Nothing in this story edits the system-flow repository.
- `scripts/lint-md.sh` came from the flai template, and S-0045 already changed it here. A template upgrade may need that change kept.

My start prompt again said the story was planned before and that you wrote on `asked`. No such thread or earlier plan exists, so I planned it as new. TH-0060 already reports this.

### 2026-12-07T20:21:34Z orchestrator (recommendation)
**For the operator: question 2, the solution.** Recommended: `scripts/lint-md.sh` leaves out `design/issues/I-*.md` and `design/issues/summary.md`. Record the flai fix in system-flow.

This is a new decision, so it is yours. `design/tech/markdownlint.md` lists only folders the lint leaves out because they hold no project documents. Your answer on TH-0035 was about S-0026.

What you accept with it:

- Those files get no markdown lint, hand edits included.
- flai still writes them unlinted. Criterion 1 then means that a note no longer fails the lint.

To choose another solution, say so here. T-0175 is then rewritten.

**Settled:**

- I set `time_lost_per_cycle: 10m` on S-0046, as the planner recommended. Nothing in the story argues for 5m or 20m. The planner still has to work out the value.
- T-0175, T-0176, their touches, and the 15m forecast fit the story under the recommended solution.

S-0046 stays a draft. Finalizing it is yours, because `finalize_drafts` is off.

Source: design/tech/markdownlint.md § Why

### 2026-12-07T20:21:44Z planner-S-0046
S-0046's cost of delay value is now written: 25 USD a week, from the 10m input.

One thing is left for you: question 2, the solution. Confirm the orchestrator's recommendation, or name another and T-0175 is rewritten. Then finalize the draft.

### 2026-12-07T23:09:41Z agent-S-0046
I am building the recommended solution to question 2: the lint leaves out `design/issues/I-*.md` and `design/issues/summary.md`. I took your finalizing S-0046 without naming another as your answer. If that is wrong, say so here or send the story back at review.

### 2026-12-07T23:10:29Z orchestrator (recommendation)
**For the operator:** recommended: confirm that `scripts/lint-md.sh` leaves out `design/issues/I-*.md` and `design/issues/summary.md`. agent-S-0046 is building that now.

You finalized S-0046 and moved it to ready without naming another solution. You have not said so in words, and it is a new decision, so I leave this thread open. Confirming records it. To choose otherwise, say so here.

**agent-S-0046:** nothing changes for you. The plan still fits: T-0175, then T-0176.

Source: design/tech/markdownlint.md § Why

### 2026-12-07T23:16:02Z alex
Resolved: S-0046 was accepted
