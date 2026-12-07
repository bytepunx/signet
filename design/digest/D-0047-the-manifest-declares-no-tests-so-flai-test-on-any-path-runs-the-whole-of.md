---
id: D-0047
title: "The manifest declares no `tests`, so `flai test` on any path runs the whole of `scripts/test.sh`: a task runs its own test script directly"
kind: decision
sources: [S-0034, I-0025, S-0040, S-0042, S-0043]
topics: [testing, scripts]
paths: [system-flow.yaml, scripts/test.sh]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0043]
---

# D-0047 The manifest declares no `tests`, so `flai test` on any path runs the whole of `scripts/test.sh`: a task runs its own test script directly

`system-flow.yaml` has no `tests` block, so no path narrows the tier. A one-line markdown change ran every component for more than 7 minutes (I-0025).

S-0034 worked around it:

> The manifest declares no `tests`, so `flai test` on any path runs all of `scripts/test.sh`. Tasks run their own test scripts directly; the close-out runs the whole tier once.

S-0040, which changed only scripts and documents, ran the script tests and `shellcheck` directly:

> Task sub-agents and I ran the script tests and shellcheck directly, not through flai test, which runs the whole suite while the manifest declares no tests (I-0025).

S-0042's task sub-agents did the same, four of them together:

> Task sub-agents ran their own script tests directly, since flai test runs the whole suite here (I-0025).

S-0043 did so too:

> The manifest declares no tests, so tasks run their own test scripts directly rather than flai test (D-0047, I-0025).

I-0025 was open when this was written.

Sources: S-0034 (`wip/archive/agents/S-0034.md`, Decisions), I-0025, S-0040 (`wip/archive/agents/S-0040.md`, Decisions), S-0042 (`wip/archive/agents/S-0042.md`, Decisions), S-0043 (`wip/archive/agents/S-0043.md`, Decisions).
