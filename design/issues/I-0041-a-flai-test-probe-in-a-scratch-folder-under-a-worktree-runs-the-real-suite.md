---
id: I-0041
title: A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root
class: efficiency
status: closed
count: 1
cost: 3m
first_reported: 2026-12-08T02:50:54Z
last_reported: 2026-12-08T02:50:54Z
updated: 2026-12-09T09:29:32Z
---

# I-0041 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root

## Description
A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root

## Instances

### 2026-12-08T02:50:54Z
Story: S-0055.
T-0203's sub-agent probed the JSON of `flai test --all` in a scratch folder under `bin/S-0055/` that had no `.git`, after it reported that `git init` was refused there. flai took the story's worktree as the root and ran the real tiers. The sub-agent stopped it during `client-csharp`. The `client-rust` tier had run against the cargo target volume that every worktree shared then. Probe `flai test` in a folder outside every checkout, as `scripts/test-tiers.sh` does with `mktemp -d`.

## Remediation

Story S-0068 remediates this issue, created from it at 2026-12-09T00:36:52Z.
Closed 2026-12-09T09:29:32Z: Fixed by a project rule in design/conventions/tooling.md: probe flai test only in a folder outside every checkout, or a scratch clone whose git top level is that folder (T-0256 reproduced it on flai 1.115.32). flai's choice of root is unchanged: it takes git's top level, and taking a scratch folder's own manifest, or refusing to pass over it, stays a system-flow change.
