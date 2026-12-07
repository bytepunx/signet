---
id: S-0059
type: story
nature: improvement
title: A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one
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
# S-0059 A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one

## Goal

This story remediates [I-0027](../../../design/issues/I-0027-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md), "A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0027 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0027 is closed with `flai issue close I-0027 --reason` saying what fixed it

## Tasks

## Notes
