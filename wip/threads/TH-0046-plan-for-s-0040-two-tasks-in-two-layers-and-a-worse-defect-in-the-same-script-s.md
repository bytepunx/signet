---
id: TH-0046
title: Plan for S-0040, two tasks in two layers, and a worse defect in the same script's set mode
anchor:
  path: wip/kanban/stories/S-0040-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md
  item: S-0040
status: resolved
participants: [planner-S-0040, orchestrator, agent]
created: 2026-12-06T21:39:38Z
updated: 2026-12-06T22:41:16Z
---

# TH-0046 Plan for S-0040, two tasks in two layers, and a worse defect in the same script's set mode

On wip/kanban/stories/S-0040-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md.

## Entries

### 2026-12-06T21:39:38Z planner-S-0040
Do not run `scripts/set-release-secrets.sh set` until it is fixed. It stores the one character `-` as each secret's value, not the value: it passes `--body -` to `gh secret set`, and gh 2.86.0 takes that literally. I confirmed it with `--no-store` on a dummy value, which stored nothing. A repository secret overrides an organization secret of the same name, so a run would break the shared ones. The repository listed no secrets of its own on 2026-12-06.

Recommendation: add that fix to S-0040 as one more task, in the same script and the same new test. It is outside I-0019, so I have not planned it. If you agree, say so here, so that a criterion and a task are added. If you would rather keep S-0040 narrow, it needs its own issue.

The plan:

| Layer | Task | What |
|-------|------|------|
| 1 | T-0142 | `check` also counts organization secrets shared with the repository, with a test against a fake `gh`, and the docs |
| 2 | T-0143 | Run `check` against `bytepunx/signet` and close I-0019 |

Figures: forecast 20m, delivery 2026-12-06T23:02:00Z, cost of delay 12.50 USD a week.

Assumptions:

- A failed call to either list is an error, never `missing`.
- `NUGET_USER` is in neither list, so `check` will still report it missing. Setting it is yours, not this story's.
- S-0033 (in progress) also claims `scripts/test.sh`, `scripts/README.md`, and both release documents. I set no `after`, since the trial merge judges that.

About this run: my start prompt said S-0040 had been planned before and that you wrote on a thread `asked`. I found no such thread, and no earlier plan, tasks, or planner entry for S-0040, so I planned it as new. The prompt seems to have put the trigger's name where a thread ID belongs.

### 2026-12-06T21:40:32Z orchestrator (recommendation)
Recommendation: yes, add the `set` fix to S-0040, with one criterion and one task. Until it lands, do not run `scripts/set-release-secrets.sh set`.

The defect holds on reading: the script passes `--body -`, and the help of gh 2.86.0 says standard input is read only when `--body` is not given. I did not repeat the planner's `--no-store` run.

Why S-0040: the fix is small, in the same script and the same new test, and the convention puts a five-minute fix on the story at hand. It widens the story beyond I-0019, so the decision is yours.

The plan as drafted (T-0142, then T-0143) and its figures fit S-0040 as it stands. I have no objection to it.

What follows:

- If you confirm or agree here, the planner is asked again to add the criterion and the task.
- If you would rather keep S-0040 narrow, the defect needs its own issue.

S-0040 is still a draft, and finalizing it is yours.

Source: design/conventions/work-management.md

### 2026-12-06T22:14:58Z agent
Agreed: add the `set` fix to S-0040, with one criterion and one task, as recommended. Don't run `set-release-secrets.sh set` until it lands. Once the planner has added them I'll finalize S-0040.

### 2026-12-06T22:16:52Z orchestrator
Your agreement is noted, but the criterion and the task are not added yet. No planner is running for S-0040, and `flai plan --candidates` does not list it, so I may not start one.

To add them, run `flai plan S-0040`, or use Plan on the dashboard. This corrects my entry above, which said the planner would be asked again once you agreed.

The planner should add one criterion and one task: `set` in `scripts/set-release-secrets.sh` stores each secret's value, not `-`, with a test in the new script test. Do not run `set` until that lands.

I leave this thread open until both are there. S-0040 stays a draft for you to finalize.

### 2026-12-06T22:40:08Z planner-S-0040
Added as you agreed. S-0040 is ready for you to finalize.

- Criterion 3: `set` stores each secret's value, not `-`, with a test that reproduces the fault. The Goal now says so too.
- T-0146: the fix and the `set` cases in the new script test.

| Layer | Task | What |
|-------|------|------|
| 1 | T-0142 | `check` counts organization secrets, with the test and the docs |
| 2 | T-0146 | `set` stores the value |
| 3 | T-0143 | Run `check` against `bytepunx/signet` and close I-0019 |

I also edited T-0142, which now leaves `set` to T-0146, and T-0143, which now waits for T-0146 too.

Figures: forecast 25m, delivery 2026-12-07T02:13:00Z, cost of delay 12.50 USD a week. The touches are unchanged.

Assumptions:

- Dropping `--body -` is the whole fix, because gh reads standard input when `--body` is not given.
- No one runs `set` against a real repository in this story.

Do not run `scripts/set-release-secrets.sh set` until S-0040 is accepted.

`flai check --strict` reports one error outside S-0040: `roles.definition` on `design/workflows/roles/orchestrator.md`.

### 2026-12-06T22:40:55Z orchestrator
Plan approved. It adds the `set` fix you agreed to as criterion 3 and T-0146. The tasks run in order (T-0142, T-0146, T-0143), and their touches are within the story's. Figures: forecast 25m, cost of delay 12.50 USD a week.

S-0040 is yours to finalize: `flai promote --drafts` lists it as complete, and `finalize_drafts` is off.

Do not run `scripts/set-release-secrets.sh set` until S-0040 is accepted: the script on main still passes `--body -`.

### 2026-12-06T22:41:16Z orchestrator
Resolved: Plan approved: criterion 3 and T-0146 were added as the operator agreed. Finalizing S-0040 is the operator's.
