---
id: S-0052
type: story
nature: improvement
title: "flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges"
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
    time_lost_per_cycle: 15m
    by: flai
    at: 2026-12-07T23:52:33Z
---
# S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges

## Goal

This story remediates [I-0016](../../../design/issues/I-0016-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md), "flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0016 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0016 is closed with `flai issue close I-0016 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0016. time_lost_per_cycle 15m carried over from I-0016's Impact section. Its Impact time_lost_per_cycle was taken rather than the 4m derived from its cost and count.
