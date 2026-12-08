---
id: D-0044
title: A story with nothing to deploy tears its kluster namespace down once its deploy passed, because stories share two agent namespaces
kind: decision
sources: [S-0024, I-0027, S-0030, S-0040, S-0022, S-0048, S-0047, S-0046, S-0051, S-0057, S-0055, S-0056, S-0059, S-0060, S-0061]
topics: [kluster, testing, deployment]
paths: [system-flow.yaml, docs/operators/kluster.md, scripts/kluster-deploy.sh]
date: 2026-12-06
status: absorbed
absorbed_by: "design/conventions/work-management.md#project-additions"
asked_again: []
cited: [S-0046, S-0047, S-0048, S-0050, S-0051, S-0055, S-0056, S-0057, S-0059, S-0060, TH-0080]
---

# D-0044 A story with nothing to deploy tears its kluster namespace down once its deploy passed, because stories share two agent namespaces

S-0024 changed only markdown under `design/issues/`, yet deployed its head before review as its pack asked. Its namespace filled the second of the two `kluster.agent_namespaces` slots, and S-0038's deploy of a Rust client fix was refused for want of one.

S-0024's agent tore its namespace down and did not redeploy at the final head:

> Tore down namespace s-0024 after its deploy passed: it held one of the two agent namespaces, S-0038's deploy was refused for want of one, and a markdown-only change has nothing to check there. Recorded as I-0027; no redeploy at the final head.

S-0030, whose branch changed nothing, asked for no deploy at all, and was accepted:

> No kluster deploy: the branch changes nothing, so there is nothing to check there, and a deploy would hold one of the two agent namespaces (I-0027).

S-0040 did the same for a branch that changed scripts and documents but nothing the deploy builds, and was accepted:

> No kluster deploy before review, although the pack asks for one: the branch changes nothing the deploy builds, and a deploy takes one of the two agent namespaces (I-0027).

S-0022 did the same for a branch that changed only markdown under `design/issues/`. Its close-out's kluster step passed with a notice, and the story was accepted:

> No kluster deploy: the branch changes only design/issues markdown, so a namespace could verify neither criterion, and I-0020 records that the deploy fails at the namespace step. The close-out's kluster step passed with a notice.

The I-0020 failure it cites is the certificate error of D-0036, for which the operator recreated the cluster. I-0020 was still open when this was written.

S-0048 did the same for a branch that changed the manifest's test tiers, scripts, CI, and documents, and was accepted:

> No kluster deploy: the branch changes nothing the deploy builds, and a deploy takes one of the two agent namespaces (D-0044, I-0027).

S-0047 did the same for a branch that closed an issue about an npm publish, and was accepted:

> No kluster deploy before review: the branch changes nothing the deploy builds, and a deploy takes one of the two agent namespaces (D-0044, I-0027).

S-0046 did the same for a branch that changed the markdown lint script, its test, and documents, and was accepted:

> No kluster deploy: the branch changes nothing the deploy builds, and a deploy takes one of the two agent namespaces (D-0044, I-0027).

S-0051 did the same for a branch that changed only the operator guide and markdown under `design/issues/`, and was accepted:

> No kluster deploy before review: the branch changes only the operator guide and `design/issues` markdown, which the deploy does not build, and a deploy takes one of the two agent namespaces (D-0044, I-0027).

A story's agent asks for the teardown of its own namespace with `flai kluster teardown S-nnnn --job`. I-0027, still open when this was written, proposes asking for a deploy only when the branch changes something the deploy builds or its checks read.

Sources: S-0024 narrative, Decisions (`wip/archive/agents/S-0024.md`); I-0027; S-0030 narrative, Decisions (`wip/archive/agents/S-0030.md`); S-0040 narrative, Decisions (`wip/archive/agents/S-0040.md`); S-0022 narrative, Decisions (`wip/archive/agents/S-0022.md`); S-0048 narrative, Decisions (`wip/archive/agents/S-0048.md`); S-0047 narrative, Decisions (`wip/archive/agents/S-0047.md`); S-0046 narrative, Decisions (`wip/archive/agents/S-0046.md`); S-0051 narrative, Decisions (`wip/archive/agents/S-0051.md`).
