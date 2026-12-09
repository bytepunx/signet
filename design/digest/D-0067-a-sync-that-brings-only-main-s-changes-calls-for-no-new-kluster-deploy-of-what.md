---
id: D-0067
title: A sync that brings only main's changes calls for no new kluster deploy of what the branch already deployed
kind: decision
sources: [S-0053]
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

alex accepted the story. signet's manifest named no kluster checks then; S-0066 was in progress to add them.

Source: S-0053 (`wip/archive/agents/S-0053.md`, Decisions).
