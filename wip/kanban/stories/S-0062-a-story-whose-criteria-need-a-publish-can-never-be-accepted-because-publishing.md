---
id: S-0062
type: story
nature: remediation
title: A story whose criteria need a publish can never be accepted, because publishing tags only accepted work
status: backlog
owner: alex
created: 2026-12-07T23:52:35Z
updated: 2026-12-07T23:52:35Z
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
    time_lost_per_cycle: 39m
    by: flai
    at: 2026-12-07T23:52:35Z
---
# S-0062 A story whose criteria need a publish can never be accepted, because publishing tags only accepted work

## Goal

This story remediates [I-0034](../../../design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md), "A story whose criteria need a publish can never be accepted, because publishing tags only accepted work". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0034 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0034 is closed with `flai issue close I-0034 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0034. time_lost_per_cycle 39m: 13m per occurrence × 3 occurrences ÷ 1 cycle of 168h (first reported 2026-12-07T04:41:59Z, 0.8 days before this story; under one cycle counts as one).
