---
id: D-0034
title: "An agent cannot prove a kluster deploy and teardown: `flai guard` refuses it `flai kluster up`, `deploy`, and `teardown`, so the scripts are proved against fake tools and a real `helm template`"
kind: decision
sources: [S-0035, TH-0026, TH-0043, S-0024]
topics: [kluster, testing, scripts, guard]
paths: [scripts/test-kluster-deploy.sh, scripts/test-kluster-teardown.sh, scripts/test-kluster-build.sh]
date: 2026-11-09
status: active
absorbed_by: ""
asked_again: []
cited: [TH-0042]
---

# D-0034 An agent cannot prove a kluster deploy and teardown: `flai guard` refuses it `flai kluster up`, `deploy`, and `teardown`, so the scripts are proved against fake tools and a real `helm template`

S-0035's criterion 3 (deploy in review, teardown removes it) cannot be proved by its agent: `flai guard` refuses agents `flai kluster up`, `deploy`, and `teardown`. The tasks prove the scripts against fake tools and a real `helm template`; the live run is for the operator or `flai serve` at review. In TH-0026 flai serve's deploy at review failed at the build step (`fork/exec` of the worktree's `scripts/kluster-build.sh`: no such file), and the operator resolved the thread by accepting S-0035.

> Criterion 3 (deploy in review, teardown removes it) cannot be proved by this agent: `flai guard` refuses agents `flai kluster up`, `deploy`, and `teardown`. The tasks prove the scripts against fake tools and a real `helm template`; the live run is for the operator or `flai serve` at review.

Since then, flai serve's notice on a failed deploy (TH-0043) says a story's agent may ask flai serve to deploy its committed head, with the MCP tool `kluster_deploy` or `flai kluster deploy S-nnnn --job`. S-0024's agent likewise asked flai serve for a job that tore down its own story's namespace.

Sources: S-0035 narrative, Decisions (`wip/archive/agents/S-0035.md`); TH-0026; TH-0043; S-0024.
