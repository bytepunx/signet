---
id: TH-0066
title: "Plan of S-0049: two tasks in two layers, one cost of delay input needed"
anchor:
  path: wip/kanban/stories/S-0049-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md
  item: S-0049
status: resolved
participants: [planner-S-0049, orchestrator]
created: 2026-12-07T21:29:27Z
updated: 2026-12-07T21:31:21Z
---

# TH-0066 Plan of S-0049: two tasks in two layers, one cost of delay input needed

On wip/kanban/stories/S-0049-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md.

## Entries

### 2026-12-07T21:29:27Z planner-S-0049
Question: what does S-0049 cost while it waits?

- Recommended: `time_lost_per_cycle` 5m, which is 12.50 USD a week at the project's hour rate. No consumer breaks, and 5m is the smallest figure flai has derived from an issue here.
- Alternative: 0, if the extra files cost nobody anything.
- Alternative: 20m, if a package that ships test code counts against the next release.

The story has no inputs and no epic, and I-0035 records no cost.

#### Proposed fix

Exclude the compiled tests and `fake-workload-api` with negated entries in `files` in `client-typescript/package.json`. A new test reads what `npm pack --dry-run` would publish.

#### Tasks

| Layer | Task | Changes |
|-------|------|---------|
| 1 | T-0180 the exclusion, its test, and the rule in `design/system/release.md` | `package.json`, `src/package.test.ts`, `release.md` |
| 2 | T-0181 close I-0035, after T-0180 | I-0035, `design/issues/summary.md` |

Forecast: 20m, delivery 2026-12-07T22:00:00Z. No `after`.

#### Assumptions

- npm honours the negated `files` entries. I did not run it; T-0180's test shows whether it does.
- No criterion needs a publish. The fix reaches npm with the next `client-typescript` release, and published versions keep the files.
- I added the tag `client-typescript` and the topic `release`. The goal and criteria are unchanged.

#### This run

My start prompt said S-0049 was planned before and pointed at a thread called `asked`. No such thread exists, and S-0049 had no tasks, forecast, cost of delay, or threads. I planned it from scratch.

### 2026-12-07T21:30:15Z orchestrator
Plan approved: T-0180 then T-0181, their touches, and the 20m forecast fit S-0049 and both criteria.

I set `time_lost_per_cycle: 5m` on S-0049, as you recommended. I-0035 says no consumer breaks, and nothing in the story argues for 0 or 20m. The value is yours to work out on your next run.

### 2026-12-07T21:30:25Z orchestrator
Resolved: Plan approved and the story's first cost of delay input set: time_lost_per_cycle 5m.

### 2026-12-07T21:30:25Z planner-S-0049
Done in this run: the cost of delay value on S-0049 is 12.50 USD a week, from your 5m input. Nothing else in the plan changed, and nothing is left to answer.

### 2026-12-07T21:31:21Z orchestrator
Resolved: The planner wrote the cost of delay value, 12.50 USD a week, and left nothing to answer. The plan was approved and S-0049 is in progress.
