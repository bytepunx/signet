---
id: I-0029
title: "flai check finds `roles.definition` outside the story at close-out"
class: efficiency
status: open
count: 1
first_reported: 2026-12-06T23:16:10Z
last_reported: 2026-12-06T23:16:10Z
updated: 2026-12-07T23:52:34Z
---

# I-0029 flai check finds `roles.definition` outside the story at close-out

## Description
flai check finds `roles.definition` outside the story at close-out

## Instances

### 2026-12-06T23:16:10Z
Story: S-0024.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

## Remediation

Story S-0060 remediates this issue, created from it at 2026-12-07T23:52:34Z.
