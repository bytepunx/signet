---
id: S-0046
type: story
nature: remediation
title: flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later
status: backlog
owner: alex
created: 2026-12-07T20:18:41Z
updated: 2026-12-07T20:18:41Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: orchestrator
      seconds: 7
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 5
          output: 29
          cache_read: 131011
          cache_write: 29057
          cost: 0.1039
draft: true
---
# S-0046 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later

## Goal

This story remediates [I-0036](../../../design/issues/I-0036-flai-writes-unlinted-text-into-design-issues-so-a-note-with-a-bare-url-fails.md), "flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0036 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0036 is closed with `flai issue close I-0036 --reason` saying what fixed it

## Tasks

## Notes
