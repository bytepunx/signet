---
id: S-0061
type: story
nature: improvement
title: flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch
status: backlog
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-07T23:52:34Z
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
    at: 2026-12-07T23:52:34Z
---
# S-0061 flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch

## Goal

This story remediates [I-0031](../../../design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md), "flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0031 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0031 is closed with `flai issue close I-0031 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0031. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T23:56:44Z, 1 day before this story; under one cycle counts as one).
