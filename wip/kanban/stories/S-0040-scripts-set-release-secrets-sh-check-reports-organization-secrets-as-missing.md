---
id: S-0040
type: story
nature: remediation
title: scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets
status: backlog
owner: alex
created: 2026-12-06T21:16:16Z
updated: 2026-12-06T21:16:16Z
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
    at: 2026-12-06T21:16:16Z
---
# S-0040 scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets

## Goal

This story remediates [I-0019](../../../design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md), "scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0019 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0019 is closed with `flai issue close I-0019 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0019. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T08:51:48Z, 0.5 days before this story; under one cycle counts as one).
