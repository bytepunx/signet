---
id: S-0039
type: story
nature: remediation
title: A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier
status: backlog
owner: alex
created: 2026-12-06T08:56:12Z
updated: 2026-12-06T08:56:12Z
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
    time_lost_per_cycle: 4m
    by: flai
    at: 2026-12-06T08:56:12Z
---
# S-0039 A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier

## Goal

This story remediates [I-0015](../../../design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md), "A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0015 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0015 is closed with `flai issue close I-0015 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0015. time_lost_per_cycle 4m: 8m per occurrence × 2 occurrences ÷ 4 cycles of 168h (first reported 2026-11-08T01:05:14Z, 28.3 days before this story).
