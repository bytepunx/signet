---
id: S-0036
type: story
nature: remediation
title: holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves
status: backlog
owner: alex
created: 2026-11-29T08:13:00Z
updated: 2026-11-29T08:13:00Z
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
    time_lost_per_cycle: 30m
    by: flai
    at: 2026-11-29T08:13:00Z
---
# S-0036 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves

## Goal

This story remediates [I-0018](../../../design/issues/I-0018-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md), "holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0018 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0018 is closed with `flai issue close I-0018 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0018. time_lost_per_cycle 30m carried over from I-0018's Impact section. Its Impact time_lost_per_cycle was taken rather than the 30m derived from its cost and count.
