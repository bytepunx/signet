---
id: S-0027
type: story
nature: remediation
title: BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set
status: cancelled
parent: E-0004
owner: alex
created: 2026-11-05T19:25:57Z
updated: 2026-12-06T18:47:40Z
transitions:
  - to: cancelled
    at: 2026-12-06T18:47:40Z
    by: alex
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: planner
      seconds: 28
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 80
          output: 4111
          cache_read: 1904545
          cache_write: 177545
          cost: 0.8388
    - kind: orchestrator
      seconds: 7
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 6
          output: 51
          cache_read: 177469
          cache_write: 30044
          cost: 0.1453
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 25m
    by: flai
    at: 2026-11-05T19:25:57Z
---
# S-0027 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set

## Goal

This story remediates [I-0005](../../../design/issues/I-0005-bsr-rate-limit-fails-stub-generation-in-the-whole-suite-test-tier-when-buf-token-is-not-set.md), "BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0005 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0005 is closed with `flai issue close I-0005 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0005. time_lost_per_cycle 25m: 30m per occurrence × 1 occurrence ÷ 1.2 cycles of 168h (first reported 2026-10-28T05:55:16Z, 8.6 days before this story).

### Planning

Written by planner-S-0027 on 2026-12-06. This story is not planned, on purpose: it is to be cancelled.

On TH-0028 the operator answered "Merge S-0023 and S-0027 into one story under E-0004". planner-S-0028 did so on 2026-11-29: S-0023 now carries I-0005, its goal, and its criterion to close it. The one step left, `flai move S-0027 cancelled --reason "merged into S-0023"`, is the operator's, since a planner moves an item to backlog and no further. Tasks, touches, a forecast, and a cost of delay written here would duplicate S-0023's plan and be thrown away, so none are written.

Nothing is lost by cancelling. The 25m time_lost_per_cycle input of this story is the operator's to add to S-0023's 50m, as planner-S-0028 proposed on TH-0028 (`flai edit S-0023 --time-lost-per-cycle 1h15m`).
- 2026-12-06T18:47:40Z: moved to cancelled: merged into S-0023
