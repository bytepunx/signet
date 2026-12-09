---
id: D-0062
title: "A `flai test` probe goes in a folder outside every checkout, because in a scratch folder under a worktree flai takes the worktree as its root and runs the real suite"
kind: cause
sources: [S-0055, I-0041, S-0061]
topics: [testing, scripts, flai]
paths: [scripts/test-tiers.sh]
date: 2026-12-08
status: absorbed
absorbed_by: "design/conventions/tooling.md#project-additions"
asked_again: []
cited: [S-0068]
---

# D-0062 A `flai test` probe goes in a folder outside every checkout, because in a scratch folder under a worktree flai takes the worktree as its root and runs the real suite

In S-0055 a sub-agent probed the JSON output of `flai test --all` in a scratch folder under the worktree's `bin/S-0055/`, which had no `.git`. flai took the story's worktree as the root and ran the real tiers until the sub-agent stopped it. No tracked file changed.

Make such a probe in a folder outside every checkout, as `scripts/test-tiers.sh` does with `mktemp -d`.

A scratch clone is the exception: it has its own `.git`, so flai takes the clone as its root. The start prompt of S-0061 granted no folder outside the project, so its agent made the clones under the git-ignored `bin/S-0061/` of the worktree. Nothing it recorded there reached this project.

Sources: S-0055 narrative, Decisions (`wip/archive/agents/S-0055.md`); I-0041, open when this was written; S-0061 narrative, Decisions and Log (`wip/archive/agents/S-0061.md`).
