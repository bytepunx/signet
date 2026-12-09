---
id: I-0042
title: flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore
class: impression
status: open
count: 1
first_reported: 2026-12-08T02:53:38Z
last_reported: 2026-12-08T02:53:38Z
updated: 2026-12-09T00:36:52Z
---

# I-0042 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore

## Description
flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore

## Instances

### 2026-12-08T02:53:38Z
Story: S-0060.
The task sub-agent of T-0198 reported that `flai guard` refused it `git for-each-ref` and `git check-ignore`, both of which only read. It read the worktree files in place of the branch refs, and the story's agent then checked the branches itself. This is the sub-agent's report; the refusal text was not captured.

## Remediation

Story S-0070 remediates this issue, created from it at 2026-12-09T00:36:52Z.
