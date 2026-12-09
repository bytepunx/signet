---
id: S-0079
type: story
nature: improvement
title: wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade
status: backlog
owner: alex
created: 2026-12-09T04:40:01Z
updated: 2026-12-09T04:40:01Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0079 wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade

## Goal

This story remediates [I-0056](../../../design/issues/I-0056-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md), "wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0056 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0056 is closed with `flai issue close I-0056 --reason` saying what fixed it

## Tasks

## Notes
