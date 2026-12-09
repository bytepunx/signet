---
id: I-0042
title: flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore
class: impression
status: closed
count: 1
first_reported: 2026-12-08T02:53:38Z
last_reported: 2026-12-08T02:53:38Z
updated: 2026-12-09T09:29:26Z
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
Closed 2026-12-09T09:29:26Z: Answered by a project rule in design/conventions/delegation.md (S-0070): a sub-agent reads refs with git branch --list, git branch -r, or git tag --list, and ignored files with git ls-files --others --ignored --exclude-standard, since flai guard (1.115.32, probed in T-0246) still refuses git for-each-ref and git check-ignore with exit 2. The rule only keeps a sub-agent from needing them. What stays flai's: counting git for-each-ref and git check-ignore among the git commands that read, which is a system-flow change for the operator to record.
