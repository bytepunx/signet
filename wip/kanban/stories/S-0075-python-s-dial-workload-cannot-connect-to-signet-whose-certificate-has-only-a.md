---
id: S-0075
type: story
nature: remediation
title: Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI
status: backlog
owner: alex
created: 2026-12-09T04:24:13Z
updated: 2026-12-09T04:26:21Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0075 Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI

## Goal

This story remediates [I-0051](../../../design/issues/I-0051-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md), "Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0051 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0051 is closed with `flai issue close I-0051 --reason` saying what fixed it

## Tasks
- T-0273 Reproduce the SPIFFE-only server certificate failure with a real TLS server and record the chosen fix as an ADR
- T-0274 Add a TLS bridge that checks the server's SPIFFE ID in place of grpc-python's hostname check
- T-0275 Make each connection of the dialed channel go through the bridge, and prove dial_workload reaches a SPIFFE-only server
- T-0276 Rewrite the Python SPIFFE documentation for a client that connects
- T-0277 Close I-0051 with what fixed it

## Notes
