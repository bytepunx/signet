---
id: S-0064
type: story
nature: improvement
title: Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict
status: backlog
owner: alex
created: 2026-12-08T03:46:28Z
updated: 2026-12-08T03:47:48Z
transitions: []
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
    - kind: orchestrator
      seconds: 12
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 10
          output: 64
          cache_read: 256929
          cache_write: 31539
          cost: 0.1874
cost_of_delay:
  inputs:
    time_lost_per_cycle: 3m
    by: flai
    at: 2026-12-08T03:46:28Z
finalized:
  by: alex
  at: 2026-12-08T03:47:48Z
---
# S-0064 Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict

## Goal

This story remediates [I-0044](../../../design/issues/I-0044-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md), "Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0044 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0044 is closed with `flai issue close I-0044 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0044. time_lost_per_cycle 3m: 3m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-08T03:16:46Z, 0 days before this story; under one cycle counts as one).
