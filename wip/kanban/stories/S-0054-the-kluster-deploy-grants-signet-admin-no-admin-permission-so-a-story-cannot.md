---
id: S-0054
type: story
nature: improvement
title: The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace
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
# S-0054 The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace

## Goal

This story remediates [I-0021](../../../design/issues/I-0021-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md), "The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0021 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0021 is closed with `flai issue close I-0021 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0021. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T21:55:52Z, 1.1 days before this story; under one cycle counts as one).
