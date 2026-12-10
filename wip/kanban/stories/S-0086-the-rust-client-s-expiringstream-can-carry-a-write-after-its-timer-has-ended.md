---
id: S-0086
type: story
nature: remediation
title: The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times
status: backlog
owner: alex
created: 2026-12-10T21:51:06Z
updated: 2026-12-10T21:51:06Z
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
    at: 2026-12-10T21:51:06Z
---
# S-0086 The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times

## Goal

This story remediates [I-0061](../../../design/issues/I-0061-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md), "The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0061 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0061 is closed with `flai issue close I-0061 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0061. time_lost_per_cycle 3m: 3m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-10T21:43:50Z, 0 days before this story; under one cycle counts as one).
