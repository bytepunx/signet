---
id: I-0033
title: The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run
class: defect
status: open
count: 1
first_reported: 2026-12-07T01:48:32Z
last_reported: 2026-12-07T01:48:32Z
updated: 2026-12-07T19:12:21Z
---

# I-0033 The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run

## Description
The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run

## Instances

### 2026-12-07T01:48:32Z
Story: S-0042.
Run 47720006138: `markdownlint-cli2` reports MD037 at line 22 of I-0012's file and MD034 (a bare URL) at line 22 of I-0020's file. The lint is the job's first step, so the workflow secret check, the script tests, and `flai check --strict` do not run in CI. The runs listed on 2026-12-06 all failed. The script tests S-0042 adds to that job will not run there until this is fixed; `scripts/test.sh` runs them.

## Remediation

Story S-0045 remediates this issue, created from it at 2026-12-07T19:12:21Z.
