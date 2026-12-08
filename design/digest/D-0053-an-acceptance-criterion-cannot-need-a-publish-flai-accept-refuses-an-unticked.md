---
id: D-0053
title: "An acceptance criterion cannot need a publish: `flai accept` refuses an unticked criterion and `flai release` tags only accepted work"
kind: decision
sources: [S-0042, I-0034, TH-0057, S-0044, TH-0058, TH-0063, S-0062]
topics: [release, planning]
paths: [docs/operators/release.md]
date: 2026-12-07
status: absorbed
absorbed_by: "design/conventions/work-management.md#project-additions"
asked_again: [TH-0063]
cited: [S-0062, T-0196]
---

# D-0053 An acceptance criterion cannot need a publish: `flai accept` refuses an unticked criterion and `flai release` tags only accepted work

S-0042's criteria 1 and 2 asked for the five clients to publish and be on their registries. Neither could be ticked before acceptance, and the story could not be accepted with them unticked (I-0034). The operator sent it back from review (TH-0057) and struck both:

> alex struck criteria 1 and 2 after sending S-0042 back (TH-0057), so the publish is outside S-0042. No follow-up story was made, since none was asked for.

S-0044's criterion 2 also asked that a `client-typescript` release carry the change. The planner had recommended dropping that clause before the work started (TH-0058). It was not edited, the story went to review with it unticked, and the operator sent it back (TH-0063). The operator then confirmed cutting the criterion to its README half, with the release as a draft story of its own, S-0047, after S-0044.

Write criteria a story can meet before acceptance, such as the package building and passing its check without publishing. A criterion about a published artifact belongs in a follow-up story that waits for the publish (I-0034).

S-0062 wrote this as a project rule in `design/conventions/work-management.md`. No tool enforces it.

Sources: S-0042 (`wip/archive/agents/S-0042.md`, Decisions), I-0034, TH-0057, S-0044 (`wip/archive/agents/S-0044.md`, Decisions), TH-0058, TH-0063, S-0062 (`wip/archive/agents/S-0062.md`, Decisions).
