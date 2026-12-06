---
id: D-0045
title: "A story remediating a `flai check` finding already fixed on main changes no code and adds no repository test: it reproduces the finding once in a scratch copy and closes the issue"
kind: decision
sources: [S-0024, I-0008, S-0026, I-0001, S-0030, I-0010]
topics: [ci, testing, roles]
paths: [design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md, design/workflows/roles, design/issues/I-0001-item-new-refuses-an-epic-given-touches-with-unrelated-doc-topic-findings.md, design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0045 A story remediating a `flai check` finding already fixed on main changes no code and adds no repository test: it reproduces the finding once in a scratch copy and closes the issue

S-0024 remediated I-0008, `roles.baseline` found outside the story at close-out. The four built-in role files had been missing from `design/workflows/roles/`, and commit 8e371d0, a flai template update, had since added them.

> No code change and no repository test: `roles.baseline` is flai's own check over files the template provides, so a test here would test flai. The finding is reproduced once in a scratch copy instead.

Removing the role files in a scratch copy brought the finding back. The agent closed I-0008 naming 8e371d0, and the operator accepted the story.

S-0026 did the same for a defect in the flai binary itself (I-0001, `item_new` refusing an epic), which a later flai release had fixed:

> Criterion 1 ticked with no test: the defect was in flai, and no test tier in this repository covers flai.

It reproduced the calls in a scratch clone, not on the real board, so no throwaway epic reached the board others watch. To show the reproduction still failed on the old release, it installed that release into the worktree's git-ignored `bin/S-0026/` with `flai self-upgrade --dir`, and left the installed flai alone. It closed I-0001, and the operator accepted the story.

S-0030 found the cause of I-0010 gone and the issue already closed by S-0032, so its branch changed nothing and it did not close the issue again:

> No test written: the cause was one stale data file, not a defect in this repository's code.

It also noted that flai 1.115.15 leaves an `item.blocked-closed` outside the story out of a story-scoped check, so that finding no longer reaches another story's close-out. The story was accepted.

Sources: S-0024 narrative, Decisions (`wip/archive/agents/S-0024.md`); I-0008; S-0026 narrative, Decisions (`wip/archive/agents/S-0026.md`); I-0001; S-0030 narrative, Decisions (`wip/archive/agents/S-0030.md`); I-0010.
