---
id: D-0034
title: "An agent cannot prove a kluster deploy and teardown: `flai guard` refuses it `flai kluster up`, `deploy`, and `teardown`, so the scripts are proved against fake tools and a real `helm template`"
kind: decision
sources: [S-0035, TH-0026, TH-0043, S-0024, S-0063]
topics: [kluster, testing, scripts, guard]
paths: [scripts/test-kluster-deploy.sh, scripts/test-kluster-teardown.sh, scripts/test-kluster-build.sh]
date: 2026-11-09
status: absorbed
absorbed_by: "design/conventions/work-management.md#project-additions"
asked_again: []
cited: [TH-0042]
---

# D-0034 An agent cannot prove a kluster deploy and teardown: `flai guard` refuses it `flai kluster up`, `deploy`, and `teardown`, so the scripts are proved against fake tools and a real `helm template`

No longer true since agents could ask `flai serve` for kluster jobs. The project additions of `design/conventions/work-management.md` now say when a story asks for a deploy and how it tears its namespace down. S-0063's agent deployed its head, saw signetd start and unseal, and tore the namespace down.

Before that, S-0035's agent recorded:

> Criterion 3 (deploy in review, teardown removes it) cannot be proved by this agent. The tasks prove the scripts against fake tools and a real `helm template`; the live run is for the operator or `flai serve` at review.

In TH-0026 that deploy at review failed at the build step, and the operator resolved the thread by accepting S-0035.

Sources: S-0035 narrative, Decisions (`wip/archive/agents/S-0035.md`); TH-0026; TH-0043; S-0024; S-0063 narrative, Decisions (`wip/archive/agents/S-0063.md`).
