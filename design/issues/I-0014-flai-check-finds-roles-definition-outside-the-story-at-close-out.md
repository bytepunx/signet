---
id: I-0014
title: "flai check finds `roles.definition` outside the story at close-out"
class: efficiency
status: closed
count: 9
first_reported: 2026-11-08T00:40:21Z
last_reported: 2026-12-06T23:02:57Z
updated: 2026-12-06T23:02:57Z
---

# I-0014 flai check finds `roles.definition` outside the story at close-out

## Description
flai check finds `roles.definition` outside the story at close-out

## Instances

### 2026-11-08T00:40:21Z
Story: S-0035.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T08:54:35Z
Story: S-0037.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T08:55:14Z
Story: S-0033.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T08:55:51Z
Story: S-0028.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T09:03:10Z
Story: S-0036.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T21:55:46Z
Story: S-0022.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T22:17:44Z
Story: S-0039.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T22:34:29Z
Story: S-0023.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T22:43:47Z
Story: S-0038.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T22:50:27Z
Story: S-0024.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T22:54:05Z
Story: S-0026.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

### 2026-12-06T23:02:57Z
Story: S-0034.
flai check found outside the story:
`design/workflows/roles/orchestrator.md`: definition.tools lists mcp__flai__verify, which the role's rules refuse: verify is neither a read every agent has nor in tools or a permission's tools; remove it, or grant it

## Remediation
Closed 2026-12-06T22:46:55Z: fixed by S-0025: verify is granted to the orchestrator role under orchestration.permissions.accept_reviews in design/workflows/roles/orchestrator.md (the commit "fix: [S-0025] grant verify to the orchestrator role under accept_reviews"). A flai template update may rewrite that file.
