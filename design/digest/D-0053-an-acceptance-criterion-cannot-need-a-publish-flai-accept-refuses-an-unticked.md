---
id: D-0053
title: "An acceptance criterion cannot need a publish: `flai accept` refuses an unticked criterion and `flai release` tags only accepted work"
kind: decision
sources: [S-0042, I-0034, TH-0057]
topics: [release, planning]
paths: [docs/operators/release.md]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0053 An acceptance criterion cannot need a publish: `flai accept` refuses an unticked criterion and `flai release` tags only accepted work

S-0042's criteria 1 and 2 asked for the five clients to publish and be on their registries. Neither could be ticked before acceptance, and the story could not be accepted with them unticked (I-0034). The operator sent it back from review (TH-0057) and struck both:

> alex struck criteria 1 and 2 after sending S-0042 back (TH-0057), so the publish is outside S-0042. No follow-up story was made, since none was asked for.

Write criteria a story can meet before acceptance, such as the package building and passing its check without publishing. I-0034 says a criterion about a published artifact belongs in a follow-up story that waits for the publish.

Sources: S-0042 (`wip/archive/agents/S-0042.md`, Decisions), I-0034, TH-0057.
