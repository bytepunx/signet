---
id: S-0081
type: story
nature: remediation
title: flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running
status: done
owner: alex
created: 2026-12-09T18:06:22Z
updated: 2026-12-09T18:50:00Z
transitions:
  - to: ready
    at: 2026-12-09T18:35:38Z
    by: alex
  - to: in-progress
    at: 2026-12-09T18:35:42Z
    by: agent-S-0081
  - to: review
    at: 2026-12-09T18:38:03Z
    by: agent-S-0081
  - to: done
    at: 2026-12-09T18:50:00Z
    by: alex
tags: []
topics: [kluster, deployment]
touches: [scripts/kluster-ready.sh, scripts/test-kluster-ready.sh, scripts/test.sh, system-flow.yaml, scripts/README.md, docs/operators/kluster.md, design/conventions/work-management.md, design/issues/I-0059-flai-serve-s-kluster-deploy-of-a-story-that-needs-none-fails-at-the-up-step.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 147
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 1
      hand_edits: 1
      work: 25
  models:
    - model: claude-sonnet-5-5
      input: 60
      output: 14467
      cache_read: 3266890
      cache_write: 129920
      cost: 0.9912
  strategic:
    - kind: planner
      seconds: 181
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 106
          output: 25776
          cache_read: 4178913
          cache_write: 255368
          cost: 1.4942
    - kind: orchestrator
      seconds: 55
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 38
          output: 262
          cache_read: 1068181
          cache_write: 175229
          cost: 0.8216
cost_of_delay:
  inputs:
    time_lost_per_cycle: 15m
    by: orchestrator
    at: 2026-12-09T18:27:16Z
  value: 37.5
  by: planner-S-0081
  at: 2026-12-09T18:28:59Z
forecast:
  duration: 1h30m
  delivery: 2026-12-09T20:30:00Z
  basis: "flai forecast now gives 20m, the median of 12 done remediation stories times size 11; I keep 1h30m because the plan has a new script with a fake-tool test, a runbook section, and a rule, which is more than that median covers; it is my estimate, not a measured one"
  by: planner-S-0081
  at: 2026-12-09T18:28:59Z
finalized:
  by: alex
  at: 2026-12-09T18:35:34Z
---
# S-0081 flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running

## Goal

This story remediates [I-0059](../../../design/issues/I-0059-flai-serve-s-kluster-deploy-of-a-story-that-needs-none-fails-at-the-up-step.md), "flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0059 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0059 is closed with `flai issue close I-0059 --reason` saying what fixed it

## Tasks
- T-0300 Add scripts/kluster-ready.sh and its test: say whether the Docker daemon and the cluster answer before a story goes to review
- T-0302 Document the stopped-daemon deploy failure and tell a story's agent to run kluster-ready.sh before review
- T-0304 Close I-0059 saying what was done and what stays with flai

## Notes

### Criterion 1 and what stays flai's

Criterion 1 is ticked with its limit (D-0063). It asks that the cause no longer occurs, and that cannot be met in this repository: flai serve deploys every story it moves to review (ADR-0292), and its `up` step runs `kluster status` before any script the manifest names, so a stopped Docker daemon still fails that deploy. TH-0115 asked to reword it, and alex finalized the story with the thread open. What this story does is let a story's agent see the stopped daemon before review: `scripts/kluster-ready.sh`, tested by `scripts/test-kluster-ready.sh` with a stopped-daemon case, and the rule in `design/conventions/work-management.md`. What stays flai's, recorded in I-0059's close: skipping the review deploy of a story that needs none, and telling a stopped daemon from a failed deploy. A daemon that stops between the script's answer and the deploy still fails it.

### Planning

The proposal the issue asks for, from its one instance (S-0079, TH-0104) and the nearby one in D-0075 (S-0080, TH-0105):

- The failure is flai's, not this project's. flai serve deploys each story it moves to review (ADR-0292), whatever the story changes, and its `up` step runs `kluster status` before any script the manifest names. With the Docker daemon stopped, that step fails and flai sends the story back. No script here runs before it, so none can stop it. Skipping the deploy of a story that needs none, or telling a stopped daemon from a failed deploy, is a change to flai, which belongs to system-flow.
- What this repository can do is let a story's agent see the stopped daemon before the move to review, and say what the operator does about it. The tasks do that: `scripts/kluster-ready.sh` with a test, a runbook and a rule, and the issue's close. They leave the cause in flai, so the first criterion, as written, cannot be met here. The thread asks to reword it.
- Not proposed: a no-op `deploy` script for a story that needs none. The `up` step is flai's and runs first, so it would not help, and the checks of a story that does need a deploy would lose theirs.

Touches, by source:

- Declared: none; the story had none.
- Design: the scripts and tests named come from `docs/operators/kluster.md` and `scripts/README.md`, which list the kluster scripts and their tests; `system-flow.yaml` and `scripts/test.sh` because D-0064 says a new test script needs its tier and its line in `test.sh`.
- Layout: `scripts/kluster-needed.sh` and `scripts/test-kluster-needed.sh` (S-0059) are the pattern for the new script and its test.
- Co-change: `flai touches suggest` listed `scripts/README.md`, `system-flow.yaml`, and `design/conventions/` files for the paths given; I kept `scripts/README.md`, `system-flow.yaml`, and `design/conventions/work-management.md`, and left out the rest as unrelated.
- No folder touches.

Figures:

- Forecast: 1h30m. `flai forecast` now gives 20m (median of 12 done remediation stories on this model, times size 11). I kept my figure because the plan has a new script with a fake-tool test, a runbook section, and a rule, which a median over all remediation stories does not cover. It is my estimate, not a measured one.
- Cost of delay: 37.50 USD a week. The input is the operator's `time_lost_per_cycle` 15m (set through the orchestrator on TH-0115, the planner's suggestion); `flai cod` works it at `planning.hour_rate` 150 USD and one cycle a week, and I wrote that value unchanged.

`after`: none. The story reads nothing another story writes.
