---
id: D-0062
title: "A `flai test` probe goes in a folder outside every checkout, because in a scratch folder under a worktree flai takes the worktree as its root and runs the real suite"
kind: cause
sources: [S-0055, I-0041]
topics: [testing, scripts, flai]
paths: [scripts/test-tiers.sh]
date: 2026-12-08
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0062 A `flai test` probe goes in a folder outside every checkout, because in a scratch folder under a worktree flai takes the worktree as its root and runs the real suite

In S-0055 a sub-agent probed the JSON output of `flai test --all` in a scratch folder under the worktree's `bin/S-0055/`, which had no `.git`. flai took the story's worktree as the root and ran the real tiers until the sub-agent stopped it. No tracked file changed.

Make such a probe in a folder outside every checkout, as `scripts/test-tiers.sh` does with `mktemp -d`.

Sources: S-0055 narrative, Decisions (`wip/archive/agents/S-0055.md`); I-0041, open when this was written.
