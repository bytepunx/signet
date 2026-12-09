---
id: D-0067
title: A sync that brings only main's changes calls for no new kluster deploy of what the branch already deployed
kind: decision
sources: [S-0053, S-0066, S-0067]
topics: [kluster, deployment, testing]
paths: [scripts/kluster-needed.sh, design/conventions/work-management.md]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0067 A sync that brings only main's changes calls for no new kluster deploy of what the branch already deployed

The project rule in [work-management.md](../conventions/work-management.md#project-additions) says a later change to what the deploy reads needs a new deploy. S-0053 had deployed its change, then synced with `main` before review, and did not deploy again:

> No new deploy after the 2026-12-09 sync: the branch's own change to what the deploy reads is the one deployed at fb05244 (now c04b689). The sync brought only main's changes, and flai serve deploys a story in review.

alex accepted the story.

S-0066 had deployed and checked its head, torn the namespace down, and changed nothing after. `scripts/kluster-needed.sh` still listed the branch's changes, which does not by itself call for another deploy:

> No further deploy before review: kluster-needed.sh lists this branch's changes, but the head, 2ae2a13, is the commit already deployed and checked, and nothing changed after it.

alex accepted that story too.

S-0067 had deployed and checked its change, then committed the close of I-0043, and did not deploy again. The commit was the branch's own, not from `main`:

> No further deploy for the commit that closes I-0043: it changes only design/issues, which the deploy does not read.

alex accepted that story too.

Sources: S-0053 (`wip/archive/agents/S-0053.md`, Decisions), S-0066 (`wip/archive/agents/S-0066.md`, Decisions), S-0067 (`wip/archive/agents/S-0067.md`, Decisions).
