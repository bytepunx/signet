---
id: S-0067
type: story
nature: remediation
title: A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed
status: backlog
owner: alex
created: 2026-12-09T00:36:51Z
updated: 2026-12-09T00:36:51Z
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
    at: 2026-12-09T00:36:51Z
---
# S-0067 A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed

## Goal

This story remediates [I-0043](../../../design/issues/I-0043-a-kluster-deploy-of-signet-runs-the-host-s-golden-path-check-whose-script.md), "A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0043 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0043 is closed with `flai issue close I-0043 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0043. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-08T02:59:31Z, 0.9 days before this story; under one cycle counts as one).
