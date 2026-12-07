---
id: S-0050
type: story
nature: improvement
title: scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally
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
# S-0050 scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally

## Goal

This story remediates [I-0003](../../../design/issues/I-0003-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is-unreachable-although-the-toolchain-image-exists-locally.md), "scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0003 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0003 is closed with `flai issue close I-0003 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0003. time_lost_per_cycle 10m: 20m per occurrence × 3 occurrences ÷ 5.9 cycles of 168h (first reported 2026-10-27T22:08:02Z, 41.1 days before this story).
