---
id: S-0056
type: story
nature: remediation
title: The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume
status: backlog
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-07T23:52:34Z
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
    time_lost_per_cycle: 5m
    by: flai
    at: 2026-12-07T23:52:34Z
---
# S-0056 The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume

## Goal

This story remediates [I-0023](../../../design/issues/I-0023-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md), "The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0023 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0023 is closed with `flai issue close I-0023 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0023. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T22:33:20Z, 1.1 days before this story; under one cycle counts as one).
