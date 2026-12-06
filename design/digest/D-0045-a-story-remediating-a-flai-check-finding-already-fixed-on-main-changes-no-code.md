---
id: D-0045
title: "A story remediating a `flai check` finding already fixed on main changes no code and adds no repository test: it reproduces the finding once in a scratch copy and closes the issue"
kind: decision
sources: [S-0024, I-0008]
topics: [ci, testing, roles]
paths: [design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md, design/workflows/roles]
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

Sources: S-0024 narrative, Decisions (`wip/archive/agents/S-0024.md`); I-0008.
