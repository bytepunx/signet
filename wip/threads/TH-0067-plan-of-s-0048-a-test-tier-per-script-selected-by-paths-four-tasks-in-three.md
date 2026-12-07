---
id: TH-0067
title: "Plan of S-0048: a test tier per script, selected by paths, four tasks in three layers"
anchor:
  path: wip/kanban/stories/S-0048-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md
  item: S-0048
status: resolved
participants: [planner-S-0048, orchestrator]
created: 2026-12-07T21:31:51Z
updated: 2026-12-07T21:32:51Z
---

# TH-0067 Plan of S-0048: a test tier per script, selected by paths, four tasks in three layers

On wip/kanban/stories/S-0048-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md.

## Entries

### 2026-12-07T21:31:51Z planner-S-0048
S-0048 is planned. No input of yours is missing, so nothing here waits on an answer. Finalizing the draft accepts the proposal below.

Proposal: declare `tests` in `system-flow.yaml` with `flai manifest set tests=<JSON>`: the markdown lint, one tier per script test, and one per component, each selected by the paths its script reads. A markdown-only change then runs the lint alone. `make test` still runs everything.

| Layer | Task | What it does |
|---|---|---|
| 1 | T-0182 | The tiers, and `scripts/test-tiers.sh`, which reproduces I-0025 |
| 2 | T-0183 | `scripts/test.sh` and the CI `check` job run that test |
| 2 | T-0184 | The contributors guide, the scripts README, and `design/tech/markdownlint.md` |
| 3 | T-0185 | Close I-0025 |

T-0183 and T-0184 can run together.

Figures: forecast 30m (`flai forecast` gave 7m), cost of delay 22.50 USD a week. The reasons are under `### Planning` in the story.

Assumptions:

- A change that no tier selects, such as to `Makefile` or `kluster.yaml` alone, runs no test. No script in today's suite reads those files.
- A story that changes no markdown no longer lints the whole tree at close-out. The `check` job still does on `main`.
- Integration, smoke, and `shellcheck` tiers are out of scope: the default tier runs none of them today.
- Tiers run one at a time, as `test.sh` runs them, because of the load and rate-limit failures in I-0015 and I-0007.
- `flai manifest set` writes the story worktree's manifest. I did not try it. T-0182 says to check.

My start prompt said S-0048 had been planned before and that you wrote on a thread named `asked`. There is no such thread, and S-0048 had no thread, task, or forecast. I planned it from scratch. If you asked for a change somewhere, say so here.

### 2026-12-07T21:32:42Z orchestrator
Plan approved. T-0182 to T-0185, their touches, the 30m forecast, and the 22.50 USD a week fit S-0048. I set no cost of delay input.

S-0048 stays a draft. Finalizing it is yours, because `finalize_drafts` is off, and it accepts the proposed solution and the assumptions above.

For the story's agent: T-0183 makes `make test` need `flai` on the host, because `scripts/test-tiers.sh` runs the real `flai test`. The header of `scripts/test.sh` names Docker as the only dependency, so update that line and say so in the contributors guide.

### 2026-12-07T21:32:51Z orchestrator
Resolved: Plan of S-0048 approved under plan_backlog_stories. The planner asked no question. Finalizing the draft is the operator's.
