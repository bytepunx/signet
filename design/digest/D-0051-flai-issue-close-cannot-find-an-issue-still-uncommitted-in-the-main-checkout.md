---
id: D-0051
title: "`flai issue close` cannot find an issue still uncommitted in the main checkout: the remediating story commits a byte-identical copy on its branch first"
kind: decision
sources: [S-0041, I-0031, S-0061]
topics: [flai, issues, git]
paths: [design/issues]
date: 2026-12-07
status: absorbed
absorbed_by: "design/conventions/continuous-improvement.md#project-additions"
asked_again: []
cited: [S-0061, T-0212, TH-0077]
---

# D-0051 `flai issue close` cannot find an issue still uncommitted in the main checkout: the remediating story commits a byte-identical copy on its branch first

I-0030 and S-0041, made from it, were written in the main checkout and not committed. `story/S-0041`, branched from main, did not hold the issue, so `flai issue close I-0030 --commit` failed with `I-0030 not found`.

The agent committed a byte-identical copy on the branch and then closed it. `flai accept` commits the main checkout's copy before it rebases (system-flow's ADR-0248), so the identical add rebases cleanly. Do not edit the main checkout's copy before acceptance.

I-0031 records the flai gap and was open when this was written.

Sources: S-0041 (`wip/archive/agents/S-0041.md`, Decisions), I-0031.
