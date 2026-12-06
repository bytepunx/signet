---
id: I-0008
title: "flai check finds `roles.baseline` outside the story at close-out"
class: efficiency
status: closed
count: 3
first_reported: 2026-11-03T02:48:50Z
last_reported: 2026-11-06T07:23:54Z
updated: 2026-12-06T22:39:00Z
---

# I-0008 flai check finds `roles.baseline` outside the story at close-out

## Description
flai check finds `roles.baseline` outside the story at close-out

## Instances

### 2026-11-03T02:48:50Z
Story: S-0010.
flai check found outside the story:
`design/workflows/roles/analyzer.md`: design/workflows/roles/analyzer.md is missing: flai runs the analyzer from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/curator.md`: design/workflows/roles/curator.md is missing: flai runs the curator from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/orchestrator.md`: design/workflows/roles/orchestrator.md is missing: flai runs the orchestrator from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/planner.md`: design/workflows/roles/planner.md is missing: flai runs the planner from the baseline it carries; run flai upgrade to add the file from the template

### 2026-11-05T20:46:48Z
Story: S-0009.
flai check found outside the story:
`design/workflows/roles/analyzer.md`: design/workflows/roles/analyzer.md is missing: flai runs the analyzer from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/curator.md`: design/workflows/roles/curator.md is missing: flai runs the curator from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/orchestrator.md`: design/workflows/roles/orchestrator.md is missing: flai runs the orchestrator from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/planner.md`: design/workflows/roles/planner.md is missing: flai runs the planner from the baseline it carries; run flai upgrade to add the file from the template

### 2026-11-06T07:23:54Z
Story: S-0031.
flai check found outside the story:
`design/workflows/roles/analyzer.md`: design/workflows/roles/analyzer.md is missing: flai runs the analyzer from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/curator.md`: design/workflows/roles/curator.md is missing: flai runs the curator from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/orchestrator.md`: design/workflows/roles/orchestrator.md is missing: flai runs the orchestrator from the baseline it carries; run flai upgrade to add the file from the template
`design/workflows/roles/planner.md`: design/workflows/roles/planner.md is missing: flai runs the planner from the baseline it carries; run flai upgrade to add the file from the template

## Remediation

Story S-0024 remediates this issue, created from it at 2026-11-05T19:24:45Z.
Closed 2026-12-06T22:39:00Z: The four built-in role files (analyzer, curator, orchestrator, planner) were missing from design/workflows/roles/. Commit 8e371d0 (chore: update flai template to latest) added them, and flai check no longer reports roles.baseline; removing them in a scratch copy brings the finding back (S-0024, T-0124).
