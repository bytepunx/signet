---
id: S-0080
type: story
nature: remediation
title: The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host
status: backlog
owner: alex
created: 2026-12-09T06:12:07Z
updated: 2026-12-09T06:12:07Z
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
    at: 2026-12-09T06:12:07Z
---
# S-0080 The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host

## Goal

This story remediates [I-0058](../../../design/issues/I-0058-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md), "The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0058 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0058 is closed with `flai issue close I-0058 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0058. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-09T05:32:56Z, 0 days before this story; under one cycle counts as one).
