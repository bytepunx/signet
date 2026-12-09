---
id: S-0074
type: story
nature: remediation
title: A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry
status: backlog
owner: alex
created: 2026-12-09T00:36:54Z
updated: 2026-12-09T00:36:54Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0074 A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry

## Goal

This story remediates [I-0048](../../../design/issues/I-0048-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md), "A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0048 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0048 is closed with `flai issue close I-0048 --reason` saying what fixed it

## Tasks

## Notes
