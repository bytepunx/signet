---
id: S-0063
type: story
nature: remediation
title: signet's server keeps serving a workload connection after the client certificate on it has expired
status: backlog
owner: alex
created: 2026-12-07T23:52:35Z
updated: 2026-12-07T23:52:35Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0063 signet's server keeps serving a workload connection after the client certificate on it has expired

## Goal

This story remediates [I-0038](../../../design/issues/I-0038-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md), "signet's server keeps serving a workload connection after the client certificate on it has expired". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0038 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0038 is closed with `flai issue close I-0038 --reason` saying what fixed it

## Tasks

## Notes
