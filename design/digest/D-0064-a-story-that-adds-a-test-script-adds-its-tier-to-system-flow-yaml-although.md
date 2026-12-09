---
id: D-0064
title: A story that adds a test script adds its tier to system-flow.yaml, although CLAUDE.md allows editing only name, description, and dashboard there
kind: decision
sources: [S-0059, S-0064]
topics: [testing, scripts]
paths: [system-flow.yaml, scripts/test.sh, scripts/test-tiers.sh]
date: 2026-12-08
status: active
absorbed_by: ""
asked_again: []
cited: [S-0052, S-0081, T-0300]
---

# D-0064 A story that adds a test script adds its tier to system-flow.yaml, although CLAUDE.md allows editing only name, description, and dashboard there

S-0059 added the `kluster-needed` tier:

> Added the kluster-needed tier to system-flow.yaml although CLAUDE.md's layout table says to edit only name, description, and dashboard: the task, scripts/README.md, and scripts/test-tiers.sh require a tier for every script test.sh runs, as earlier stories added them.

`scripts/test-tiers.sh` fails when a script that `test.sh` runs has no tier. The operator accepted the story.

S-0064 added the `convention-merge` tier the same way, by hand rather than with `flai manifest set`, changing only the `tests` list. The operator accepted that story too.

Sources: S-0059 (`wip/archive/agents/S-0059.md`, Decisions), S-0064 (`wip/archive/agents/S-0064.md`, Decisions).
