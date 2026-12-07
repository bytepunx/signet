---
id: D-0047
title: "The manifest declares no `tests`, so `flai test` on any path runs the whole of `scripts/test.sh`: a task runs its own test script directly"
kind: decision
sources: [S-0034, I-0025, S-0040, S-0042, S-0043, S-0048]
topics: [testing, scripts]
paths: [system-flow.yaml, scripts/test.sh]
date: 2026-12-06
status: absorbed
absorbed_by: "design/system/release.md#tests-before-review"
asked_again: []
cited: [S-0043, S-0048]
---

# D-0047 The manifest declares no `tests`, so `flai test` on any path runs the whole of `scripts/test.sh`: a task runs its own test script directly

No longer true since S-0048, accepted 2026-12-07: `system-flow.yaml` now declares `tests`, and `flai test` runs only the tiers that the changed paths select. `design/system/release.md`, under "Tests before review", says how.

Before that, the manifest had no `tests` block, so `flai test` on any path ran the whole of `scripts/test.sh`. A one-line markdown change ran every component for more than 7 minutes (I-0025). S-0034, S-0040, S-0042, and S-0043 had their tasks run their own test scripts directly.

I-0025 closed with:

> `system-flow.yaml` now declares a test tier per script, selected by the paths that script reads, so a change to one markdown file outside the components runs the `markdown` tier alone. `scripts/test-tiers.sh` holds the selection and fails when a script of `scripts/test.sh` or a component has no tier. S-0048.

Sources: I-0025, and the narratives of S-0034, S-0040, S-0042, S-0043, and S-0048 under `wip/archive/agents/`.
