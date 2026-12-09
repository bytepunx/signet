---
id: S-0082
type: story
nature: remediation
title: Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase
status: backlog
owner: alex
created: 2026-12-09T18:06:23Z
updated: 2026-12-09T18:06:23Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0082 Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase

## Goal

This story remediates [I-0060](../../../design/issues/I-0060-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md), "Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0060 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0060 is closed with `flai issue close I-0060 --reason` saying what fixed it

## Tasks

## Notes
