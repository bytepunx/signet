---
id: D-0054
title: "A release fix that lies only in `.github/` or `scripts/` tags nothing, so the story also changes a file in each component folder it must republish"
kind: decision
sources: [S-0042, I-0032]
topics: [release, ci, scripts]
paths: [".github/workflows", scripts, docs/operators/release.md]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0054 A release fix that lies only in `.github/` or `scripts/` tags nothing, so the story also changes a file in each component folder it must republish

`flai release --pending` tags only the components an accepted story's commits changed. S-0042 fixed five failed client publishes, several of them in workflows or scripts alone:

> Each client folder gets a true change, because flai tags only the components the commits touch.

The change is a real one, such as to the component's `README.md`. S-0042 also carried the tag `client-rust` as its delivery component, so `flai release` could plan a story that touched several components; the other components it touched get a patch.

The runbook says the same in [docs/operators/release.md](../../docs/operators/release.md), under "If a release workflow fails".

Sources: S-0042 (`wip/archive/agents/S-0042.md`, Decisions), I-0032.
