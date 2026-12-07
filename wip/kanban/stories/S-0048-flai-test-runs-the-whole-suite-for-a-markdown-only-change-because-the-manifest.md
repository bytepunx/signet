---
id: S-0048
type: story
nature: improvement
title: flai test runs the whole suite for a markdown-only change, because the manifest declares no tests
status: backlog
owner: alex
created: 2026-12-07T21:27:23Z
updated: 2026-12-07T21:27:23Z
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
    time_lost_per_cycle: 9m
    by: flai
    at: 2026-12-07T21:27:23Z
---
# S-0048 flai test runs the whole suite for a markdown-only change, because the manifest declares no tests

## Goal

This story remediates [I-0025](../../../design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md), "flai test runs the whole suite for a markdown-only change, because the manifest declares no tests". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0025 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0025 is closed with `flai issue close I-0025 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0025. time_lost_per_cycle 9m: 3m per occurrence × 3 occurrences ÷ 1 cycle of 168h (first reported 2026-12-06T22:46:49Z, 0.9 days before this story; under one cycle counts as one).
