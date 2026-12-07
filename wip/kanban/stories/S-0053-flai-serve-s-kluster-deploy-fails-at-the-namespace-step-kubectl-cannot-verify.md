---
id: S-0053
type: story
nature: remediation
title: "flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)"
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
# S-0053 flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)

## Goal

This story remediates [I-0020](../../../design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md), "flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0020 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0020 is closed with `flai issue close I-0020 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0020. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T09:00:07Z, 1.6 days before this story; under one cycle counts as one).
