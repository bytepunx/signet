---
id: S-0069
type: story
nature: remediation
title: Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock
status: backlog
owner: alex
created: 2026-12-09T00:36:52Z
updated: 2026-12-09T00:36:52Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0069 Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock

## Goal

This story remediates [I-0040](../../../design/issues/I-0040-cancelling-the-rust-client-s-wait-for-restart-has-no-effect-while-it-waits-for.md), "Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0040 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0040 is closed with `flai issue close I-0040 --reason` saying what fixed it

## Tasks

## Notes
