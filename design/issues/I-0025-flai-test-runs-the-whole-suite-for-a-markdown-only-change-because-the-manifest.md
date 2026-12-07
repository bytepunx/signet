---
id: I-0025
title: flai test runs the whole suite for a markdown-only change, because the manifest declares no tests
class: efficiency
status: open
count: 3
cost: 3m
first_reported: 2026-12-06T22:46:49Z
last_reported: 2026-12-07T19:33:35Z
updated: 2026-12-07T21:27:23Z
---

# I-0025 flai test runs the whole suite for a markdown-only change, because the manifest declares no tests

## Description
flai test runs the whole suite for a markdown-only change, because the manifest declares no tests

## Instances

### 2026-12-06T22:46:49Z
Story: S-0025.
`flai test` on `design/workflows/roles/orchestrator.md`, a one-line front matter change, ran the `test` tier, every component through `scripts/test.sh`, for 7m26s. `system-flow.yaml` has no `tests` block, so no path narrows the tier.

### 2026-12-06T23:22:50Z
Story: S-0040.
S-0040 changed only scripts and docs. With no tests declared, flai test would have run the whole suite, so its tasks ran the script tests and shellcheck by hand.

### 2026-12-07T19:33:35Z
Story: S-0044.
A TypeScript-only story: flai test would have run every component's tests, so each task ran scripts/test-client-typescript.sh directly instead.

## Remediation

Story S-0048 remediates this issue, created from it at 2026-12-07T21:27:23Z.
