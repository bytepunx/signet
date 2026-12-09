---
id: S-0068
type: story
nature: improvement
title: A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root
status: backlog
owner: alex
created: 2026-12-09T00:36:52Z
updated: 2026-12-09T00:36:52Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 3m
    by: flai
    at: 2026-12-09T00:36:52Z
---
# S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root

## Goal

This story remediates [I-0041](../../../design/issues/I-0041-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md), "A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0041 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0041 is closed with `flai issue close I-0041 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0041. time_lost_per_cycle 3m: 3m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-08T02:50:54Z, 0.9 days before this story; under one cycle counts as one).
