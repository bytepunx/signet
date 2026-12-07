---
id: S-0055
type: story
nature: improvement
title: The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause
status: backlog
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-07T23:52:33Z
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
    at: 2026-12-07T23:52:33Z
---
# S-0055 The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause

## Goal

This story remediates [I-0022](../../../design/issues/I-0022-the-close-out-keeps-only-the-tail-of-scripts-test-sh-so-a-component-that-fails.md), "The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0022 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0022 is closed with `flai issue close I-0022 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0022. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T22:29:06Z, 1.1 days before this story; under one cycle counts as one).
