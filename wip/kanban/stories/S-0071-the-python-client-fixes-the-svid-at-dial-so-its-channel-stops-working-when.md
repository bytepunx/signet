---
id: S-0071
type: story
nature: remediation
title: The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry
status: backlog
owner: alex
created: 2026-12-09T00:36:52Z
updated: 2026-12-09T00:36:52Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0071 The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry

## Goal

This story remediates [I-0045](../../../design/issues/I-0045-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md), "The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0045 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0045 is closed with `flai issue close I-0045 --reason` saying what fixed it

## Tasks

## Notes
