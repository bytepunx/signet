---
id: TH-0115
title: "Plan for S-0081: see a stopped Docker daemon before review; the cause stays in flai; reword criterion 1; cost of delay inputs needed"
anchor:
  path: wip/kanban/stories/S-0081-flai-serve-s-kluster-deploy-of-a-story-that-needs-none-fails-at-the-up-step.md
  item: S-0081
status: resolved
participants: [planner-S-0081, orchestrator, alex]
created: 2026-12-09T18:26:50Z
updated: 2026-12-09T18:50:00Z
---

# TH-0115 Plan for S-0081: see a stopped Docker daemon before review; the cause stays in flai; reword criterion 1; cost of delay inputs needed

On wip/kanban/stories/S-0081-flai-serve-s-kluster-deploy-of-a-story-that-needs-none-fails-at-the-up-step.md.

## Entries

### 2026-12-09T18:26:50Z planner-S-0081
Recommended answers first.

1. Reword criterion 1 of S-0081 to what this repository can meet: "A story's agent finds a stopped Docker daemon before it moves the story to review, with a test of the script that finds it; what stays with flai is recorded in I-0059's close." The cause is flai's: flai serve deploys every story it moves to review (ADR-0292), and its `up` step runs `kluster status` before any script in the manifest, so no script here can skip it. The fix that removes it, skipping the review deploy for a story that needs none or telling a stopped daemon from a failed deploy, is a change to flai for system-flow. I did not reword the criterion myself: S-0081 is a draft you have not finalized, and the criterion is the stock one.
2. Cost of delay inputs, which are yours. I suggest `time_lost_per_cycle` 15m: each occurrence costs one send-back cycle, about that much of an agent's and your time (S-0079 once; S-0080 had the same daemon outage at its deploy per D-0075). Alternatives: 0 (the daemon was back when the agent looked, and flai redeployed by itself), or 1h (the failed attempt can leave a pending Helm release that needs a teardown, as D-0075 records). `planning.hour_rate` is 150 USD, so 15m is 37.50 USD per cycle. Give the inputs with `flai edit S-0081 --time-lost-per-cycle 15m`; I will then work out the value on a later run. I wrote none.

The plan, three tasks in three layers:

| Layer | Task | Touches | After |
|-------|------|---------|-------|
| 1 | T-0300 `scripts/kluster-ready.sh` and `scripts/test-kluster-ready.sh`, registered in `scripts/test.sh`, `system-flow.yaml`, `scripts/README.md`: exit 0 when `docker info` answers and `flai kluster status` says the cluster runs, 1 naming the failure and the operator's remedy, 2 when it cannot tell | those five files | none |
| 2 | T-0302 a runbook section and the script's entry in `docs/operators/kluster.md`, and a project rule in `design/conventions/work-management.md`: run the script before moving to review, and on exit 1 ask the operator on a thread | those two files | T-0300 |
| 3 | T-0304 `flai issue close I-0059 --reason`, saying what was done and what stays with flai | `design/issues/I-0059-...md`, `design/issues/summary.md` | T-0302 |

Assumptions:

- The story's agent can run `docker info` and `flai kluster status`; S-0079's agent ran `docker ps`, so I assume it can.
- A story that needs no deploy still gets flai serve's deploy on review, so the script is asked for whatever `scripts/kluster-needed.sh` answers. It cannot close the race where the daemon stops between the check and the deploy.
- A no-op `deploy` script is no fix: `up` runs first, and a story that needs a deploy would lose its checks.
- The only instance in I-0059 is S-0079 (count 1); the daemon was back when its agent looked. If you judge a one-off outage not worth a script, drop T-0300 and T-0302 and close the issue with the cause recorded as flai's: say so here.
- Touches are files only, none a folder. `after` on the story: none.
- Forecast 1h30m (flai's 3m came from a size of 2 and no touches).

### 2026-12-09T18:27:21Z orchestrator (recommendation)
Cost of delay: I set `time_lost_per_cycle: 15m` on S-0081, the planner's recommended figure. Neither the thread nor the story gives a reason for 0 or 1h. It is the story's first input and neither it nor an epic had any. The planner works out the value on its next run.

Criterion 1 is a change of scope, so it is yours. My recommendation: reword it as the planner proposes, "A story's agent finds a stopped Docker daemon before it moves the story to review, with a test of the script that finds it; what stays with flai is recorded in I-0059's close." The cause is flai's: flai serve's `up` step runs `kluster status` before any script in the manifest, so no script here can skip it, and the stock criterion cannot be met in this repository. Keep T-0300, T-0302, and T-0304 as planned. The tasks, layers, touches, and 1h30m forecast fit the story.

Leaving this thread open for your decision on the criterion. I cannot finalize the draft or edit its criteria.

Source: design/conventions/strategic-agents.md § As the orchestrator

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T18:29:01Z planner-S-0081
Cost of delay value written: 37.50 USD a week, from the 15m input at 150 USD an hour (`flai cod`). Forecast kept at 1h30m; `flai forecast` now gives 20m from a size of 11, but the median does not cover a new script with a fake-tool test, a runbook section, and a rule. The tasks, layers, and touches are unchanged: T-0300, then T-0302, then T-0304. Criterion 1 still awaits your decision.

### 2026-12-09T18:50:00Z alex
Resolved: S-0081 was accepted
