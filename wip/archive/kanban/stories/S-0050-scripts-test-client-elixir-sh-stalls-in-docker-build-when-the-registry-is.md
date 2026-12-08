---
id: S-0050
type: story
nature: improvement
title: scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally
status: done
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-08T02:46:16Z
transitions:
  - to: ready
    at: 2026-12-08T01:18:43Z
    by: alex
  - to: in-progress
    at: 2026-12-08T01:18:48Z
    by: agent-S-0050
  - to: review
    at: 2026-12-08T01:21:57Z
    by: agent-S-0050
  - to: done
    at: 2026-12-08T02:46:16Z
    by: alex
tags: []
topics: [client-elixir, elixir, scripts]
touches: [scripts/test-ensure-client-elixir-image.sh, design/tech/elixir.md, design/issues/I-0003-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is-unreachable-although-the-toolchain-image-exists-locally.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 194
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 1
      work: 24
  models:
    - model: claude-sonnet-5-5
      input: 72
      output: 16737
      cache_read: 3646135
      cache_write: 152476
      cost: 1.1246
  strategic:
    - kind: planner
      seconds: 10
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 58
          output: 8601
          cache_read: 3253844
          cache_write: 102876
          cost: 0.9783
    - kind: orchestrator
      seconds: 23
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 13
          output: 85
          cache_read: 311415
          cache_write: 74205
          cost: 0.2452
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-12-07T23:52:33Z
  value: 25
  by: planner-S-0050
  at: 2026-12-07T23:55:09Z
forecast:
  duration: 8m
  delivery: 2026-12-08T00:11:00Z
  basis: "flai forecast's median of 80s per unit over 11 done improvement stories times size 6, kept: S-0021, the larger fix before it, took 6m31s of agent work."
  by: planner-S-0050
  at: 2026-12-07T23:55:09Z
finalized:
  by: alex
  at: 2026-12-08T01:18:36Z
---
# S-0050 scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally

## Goal

This story remediates [I-0003](../../../design/issues/I-0003-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is-unreachable-although-the-toolchain-image-exists-locally.md), "scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0003 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0003 is closed with `flai issue close I-0003 --reason` saying what fixed it

## Tasks
- T-0193 Pin I-0003's case in the image test: an unreachable registry does not stop a run whose image is current
- T-0194 Document when the Elixir toolchain image is built and what to do when that build hangs unattended
- T-0197 Close I-0003, naming S-0021's fix and what this story added

## Notes

Cost of delay inputs set by flai from I-0003. time_lost_per_cycle 10m: 20m per occurrence × 3 occurrences ÷ 5.9 cycles of 168h (first reported 2026-10-27T22:08:02Z, 41.1 days before this story).

### Planning

Proposed solution: no new script behaviour. S-0021, accepted 2026-11-06, already removed the cause in the title. `scripts/ensure-client-elixir-image.sh` builds only when the image is missing or stale. All three instances of I-0003 are dated 2026-10-27, before that fix. What is left is to pin I-0003's case in a test, write down the workaround for a build that is still needed, and close the issue. No `after`: S-0021's output is already on main.

| Touch | Source | Why |
|---|---|---|
| `scripts/test-ensure-client-elixir-image.sh` | layout | The test of the skip, which criterion 1 asks for |
| `design/tech/elixir.md` | design | Its `Building and testing` section says nothing of when the image is built |
| `design/issues/I-0003-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is-unreachable-although-the-toolchain-image-exists-locally.md` | criteria | Criterion 2 closes it |
| `design/issues/summary.md` | layout | `flai issue close` regenerates it |

The paths `flai touches suggest` listed from co-change are left out: no task changes a script that runs the image.

- Forecast 8m, delivery 2026-12-08T00:11:00Z: both are `flai forecast`'s. The delivery assumes the story is finalized and pulled at once.
- Cost of delay 25 USD a week: `flai cod`'s, from the input of 10m a cycle. It stands as derived, but it likely overstates the loss now, because no occurrence is recorded since S-0021. No measured figure replaces it, and the input is not the planner's to change.
