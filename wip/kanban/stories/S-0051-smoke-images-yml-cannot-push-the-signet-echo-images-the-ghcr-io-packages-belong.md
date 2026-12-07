---
id: S-0051
type: story
nature: remediation
title: "smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository"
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
    time_lost_per_cycle: 30m
    by: flai
    at: 2026-12-07T23:52:33Z
---
# S-0051 smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository

## Goal

This story remediates [I-0013](../../../design/issues/I-0013-smoke-images-yml-cannot-push-the-signet-echo-images-the-ghcr-io-packages-belong.md), "smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0013 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0013 is closed with `flai issue close I-0013 --reason` saying what fixed it

## Tasks

## Notes

Cost of delay inputs set by flai from I-0013. time_lost_per_cycle 30m carried over from I-0013's Impact section. Its Impact time_lost_per_cycle was taken rather than the 7m derived from its cost and count.
