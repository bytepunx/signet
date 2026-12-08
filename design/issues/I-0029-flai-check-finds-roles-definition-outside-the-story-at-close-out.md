---
id: I-0029
title: "flai check finds `roles.definition` outside the story at close-out"
class: efficiency
status: closed
count: 1
first_reported: 2026-12-06T23:16:10Z
last_reported: 2026-12-06T23:16:10Z
updated: 2026-12-08T02:52:54Z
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
Closed 2026-12-08T02:52:54Z: Fixed already by S-0025, in the commit "fix: [S-0025] grant verify to the orchestrator role under accept_reviews", which grants `verify` in `design/workflows/roles/orchestrator.md`. The close-out of S-0024 recorded this issue from a check it ran before that commit reached `main`, and wrote it after I-0014, the same finding, was closed. A flai template update may rewrite the role file and bring the finding back (D-0043).
