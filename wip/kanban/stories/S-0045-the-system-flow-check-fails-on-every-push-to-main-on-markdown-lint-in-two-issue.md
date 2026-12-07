---
id: S-0045
type: story
nature: remediation
title: The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run
status: backlog
owner: alex
created: 2026-12-07T19:12:21Z
updated: 2026-12-07T19:12:21Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0045 The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run

## Goal

This story remediates [I-0033](../../../design/issues/I-0033-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md), "The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0033 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0033 is closed with `flai issue close I-0033 --reason` saying what fixed it

## Tasks

## Notes
