---
id: S-0084
type: story
nature: improvement
title: The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock
status: backlog
owner: alex
created: 2026-12-10T20:36:43Z
updated: 2026-12-10T20:36:43Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0084 The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock

## Goal

This story remediates [I-0053](../../../design/issues/I-0053-the-rust-client-s-wait-for-restart-leaves-its-bundle-watch-running-after-it.md), "The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0053 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0053 is closed with `flai issue close I-0053 --reason` saying what fixed it

## Tasks

## Notes
