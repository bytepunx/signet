---
id: S-0083
type: story
nature: remediation
title: A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused
status: backlog
owner: alex
created: 2026-12-10T20:36:42Z
updated: 2026-12-10T20:36:42Z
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
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-12-10T20:36:42Z
---
# S-0083 A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused

## Goal

This story remediates [I-0055](../../../design/issues/I-0055-a-commit-on-a-story-s-branch-after-its-move-to-review-leaves-the-review-s-state.md), "A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0055 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0055 is closed with `flai issue close I-0055 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0055. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-09T01:27:15Z, 1.8 days before this story; under one cycle counts as one).
