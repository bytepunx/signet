---
id: ADR-0005
title: "The convention files merge by union, so two stories' project rules never conflict, and a person reads the file for what union cannot keep apart"
status: accepted
date: 2026-12-09
supersedes: []
superseded_by: []
---

# ADR-0005 The convention files merge by union, so two stories' project rules never conflict, and a person reads the file for what union cannot keep apart

## Context

A project rule goes under `## Project additions`, at the end of a convention file. Two stories in progress that each add one change the same place, so the second to sync stops on a conflict ([I-0044](../issues/I-0044-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md)). `CHANGELOG.md` already merges by union for the same reason.

## Decision

`.gitattributes` gives `design/conventions/*.md` the `merge=union` attribute. `scripts/test-convention-merge.sh` reproduces the conflict and pins what union does, in a rebase and in a trial merge. The operator chose this on thread TH-0086, knowing the costs below.

## Consequences

Two rules that differ in their first and last lines merge whole, with no conflict. Union is not safe in other cases, and the baseline above the marker merges the same way.

| Two stories | Union result | Reported by |
|---|---|---|
| append rules ending with the same line | the line stays once, under the second rule; the first loses it | nothing |
| append rules starting with the same line | the line stays once; the two read as one rule | nothing |
| reword one rule | both wordings stay | nothing |
| set different `updated` dates | both lines stay | `flai check`, as an error |

After a sync that brings `main`'s changes to a convention file the story also changed, the story's agent reads the file and repairs it, as [git.md](../conventions/git.md) says.

`.gitattributes` comes from the template, so `flai upgrade` may report it as a conflict. The project keeps the line.

## Alternatives considered

- A merge driver of the project's own that keeps both blocks whole. It needs `git config` in every clone, and a clone without it falls back to the ordinary conflict.
- A rule that each project rule goes in the convention file of its topic. The conflict gets rarer and stays.
- One file per rule. It moves the conflict to the index in `design/conventions/README.md`.
