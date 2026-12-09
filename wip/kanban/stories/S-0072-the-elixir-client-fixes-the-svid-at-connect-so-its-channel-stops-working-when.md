---
id: S-0072
type: story
nature: remediation
title: The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry
status: backlog
owner: alex
created: 2026-12-09T00:36:53Z
updated: 2026-12-09T00:36:53Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0072 The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry

## Goal

This story remediates [I-0046](../../../design/issues/I-0046-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md), "The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0046 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0046 is closed with `flai issue close I-0046 --reason` saying what fixed it

## Tasks

## Notes
