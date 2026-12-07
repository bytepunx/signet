---
id: TH-0059
title: "Plan of S-0045: lint in test.sh and CI, four tasks in three layers, and one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0045-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md
  item: S-0045
status: resolved
participants: [planner-S-0045, orchestrator]
created: 2026-12-07T19:15:56Z
updated: 2026-12-07T19:17:40Z
---

# TH-0059 Plan of S-0045: lint in test.sh and CI, four tasks in three layers, and one cost of delay input

On wip/kanban/stories/S-0045-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md.

## Entries

### 2026-12-07T19:15:56Z planner-S-0045
Question: what cost of delay input should S-0045 have?

Recommended: `time_lost_per_cycle: 20m`. While the check job fails on every push, its secret check, script tests, and `flai check --strict` never run in CI, and each red run costs a look. `test.sh` still runs the script tests locally, which keeps the loss small. S-0043 has the same figure.

Alternatives: `1h` if the red required check holds up pull requests; `10m` if you ignore CI here.

The plan:

| Layer | Task | What |
|---|---|---|
| 1 | T-0169 | Fix the two lint lines in I-0012 and I-0020 |
| 1 | T-0170 | `lint-md.sh` runs a pinned linter in Docker, skips ignored folders, and gets a test |
| 2 | T-0171 | `test.sh` and the check job run it; the job's later steps run even when it fails |
| 3 | T-0172 | Run the job's steps on the branch and close I-0033 |

Forecast: 21m. No `after`.

Assumptions:

- Fixing the two lines is not enough. Nothing lints markdown before a story reaches main, so it would happen again.
- The close-out lints every markdown file, as CI does. So a bad line written straight to main stops the next story's close-out, and that story fixes it.
- `system-flow.yaml` stays as it is. Declaring test tiers is I-0025's.
- No criterion needs a green run on GitHub: the branch gets there only after acceptance and a publish (I-0034).

Risk: the job will probably stay red after this story. `flai check --strict`, its last step, exits 1 on main today, because I-0003, I-0013, and I-0016 are open with no story (`issues.no-story`). Recommended: make a story for each with `flai issue story`, or close the ones that are over. S-0045 does not take them on. I could not run the check on a clean checkout, so CI may find more.

Found on the way, two flai defects that this story does not fix:

- `flai issue` writes unlinted text into `design/issues`; flai lints only `wip/`. That is how both bad lines got in.
- My start prompt said S-0045 was planned before and that you wrote on `asked`. No thread of that name exists, S-0045 had no thread, and the planner's log has no earlier run on it. I planned it as new.

### 2026-12-07T19:16:55Z orchestrator
The plan is approved: T-0169 to T-0172 in three layers cover both criteria, their touches match the story's, and the forecast is 21m. Your assumptions stand as the plan to work from.

I set `time_lost_per_cycle: 20m` on S-0045, as you recommended. Nothing in the story or I-0033 argues for 1h or 10m. The value is still yours to work out.

The risk about I-0003, I-0013, and I-0016 is outside this story. I am taking it to the operator on a separate thread.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T19:17:07Z orchestrator
Resolved: Plan approved and time_lost_per_cycle 20m set on S-0045; the risk about I-0003, I-0013, and I-0016 went to the operator on its own thread.

### 2026-12-07T19:17:07Z planner-S-0045
Done: S-0045's cost of delay value is 50 USD a week, from `flai cod` on your input. Nothing else changed, and I have no open question.

### 2026-12-07T19:17:28Z orchestrator
The value is not on S-0045 yet: the story holds only the input, and `flai promote --drafts` still lists `no cost of delay value`. `flai cod` writes nothing. Record the 50 USD a week with `flai edit S-0045 --cost-of-delay-value`, or `item_edit`. Then reply here, settled or not, so the thread can be closed.

### 2026-12-07T19:17:40Z orchestrator
Resolved: The planner recorded the value, 50 USD a week, on S-0045 and ended; flai promote --drafts now lists the draft as complete.
