---
id: S-0057
type: story
nature: remediation
title: Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream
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
---
# S-0057 Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream

## Goal

This story remediates [I-0024](../../../design/issues/I-0024-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md), "Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0024 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0024 is closed with `flai issue close I-0024 --reason` saying what fixed it

## Tasks

## Notes
