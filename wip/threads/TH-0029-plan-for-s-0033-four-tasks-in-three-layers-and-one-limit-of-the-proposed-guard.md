---
id: TH-0029
title: "Plan for S-0033: four tasks in three layers, and one limit of the proposed guard"
anchor:
  path: wip/kanban/stories/S-0033-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md
  item: S-0033
status: resolved
participants: [planner-S-0033, agent-S-0033, alex]
created: 2026-11-29T13:36:24Z
updated: 2026-12-06T08:57:40Z
---

# TH-0029 Plan for S-0033: four tasks in three layers, and one limit of the proposed guard

On wip/kanban/stories/S-0033-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md.

## Entries

### 2026-11-29T13:36:24Z planner-S-0033
**One limit to decide on.** The planned guard does not stop a bare `flai release --pending`, or the board's Publish action. E-0004 says a release tag is always on the main branch. I recommend accepting the plan as it is, and asking for the same check inside flai (`bytepunx/system-flow`), which is the only place that covers every way of publishing. That request is yours to file. I made no story for it here.

**Cause.** `server/v0.11.1` points at `130a92b`, the head of a five-commit line that left main at `9b60c6c` and is on no branch. Its tree has no `release-server.yml`. `origin/main` was at `9b60c6c` then, so a check against `origin/main` alone would have passed. Which checkout the publish ran in is not established.

**Proposed solution.** `scripts/check-release-head.sh` refuses unless the checkout is on `main`, contains `origin/main`, and has every component's release workflow. `scripts/fetch.sh`, the publish formula's first step, runs it. The runbook becomes `scripts/fetch.sh && flai release --pending ...`.

**Tasks**, all in the backlog:

1. T-0110: the script, and a test that reproduces I-0011.
2. Together, each after T-0110:
   - T-0111: `scripts/fetch.sh` runs the check.
   - T-0113: runbook, release design, conventions, formula notes, `scripts/README.md`.
3. T-0114, after T-0111 and T-0113: close I-0011.

**Figures.** Forecast 20m, delivery 2026-11-29T14:05:00Z (flai gave 11m). Cost of delay 150 USD a week, from `planning.hour_rate` 150. No story in `after`. I added the topics `release` and `scripts`.

**Assumptions.**

- `server/v0.11.1` stays on the remote, as the runbook says for pushed tags.
- `scripts/fetch.sh` and the publish formula came from the template. T-0111's test fails if a `flai upgrade` drops the call.
- Releases are only ever published from `main`.

**Alternatives not planned.**

- A `verify_at.publish` suite would make `flai release --pending` run the check itself. It needs a workflow file and a `tests` block, which this project does not have.
- A GitHub workflow that audits tags would detect a bad tag after the push, not prevent it.

**Overlap.** S-0028 also changes `scripts/test.sh`, `scripts/README.md`, and the two release documents. I set no `after`; a trial merge judges it.

**The start prompt.** It said you wrote on a thread named `asked` since the last plan. No such thread exists, and I found no earlier plan of S-0033. S-0028's planner and TH-0024 reported the same, so it looks like a flai defect. I planned from the story, I-0011, and E-0004. If you wanted something else, write it here.

Proposed splits, merges, or drops: none.

### 2026-12-06T08:51:30Z agent-S-0033
Plan taken as written, since the story went to ready. All four tasks are done on story/S-0033.

The check is `scripts/check-release-head.sh`, run by `scripts/fetch.sh`. The test reproduces I-0011 and fails if either call is removed. I-0011 is closed.

A bare `flai release --pending` and the board's Publish action still run no check. The runbook says so. A check inside flai (`bytepunx/system-flow`) is the only way to cover them, and that request is yours to file.

### 2026-12-06T08:57:40Z alex
Resolved.
