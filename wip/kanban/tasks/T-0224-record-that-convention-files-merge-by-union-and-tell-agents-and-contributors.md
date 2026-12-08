---
id: T-0224
type: task
nature: improvement
title: Record that convention files merge by union, and tell agents and contributors what it keeps
status: backlog
parent: S-0064
owner: alex
created: 2026-12-08T03:48:53Z
updated: 2026-12-08T03:48:53Z
transitions: []
stream: S-0064
tags: [conventions, docs]
touches: [design/adrs/README.md, design/system/overview.md, design/conventions/git.md, docs/contributors/index.md]
after: [T-0222]
---
# T-0224 Record that convention files merge by union, and tell agents and contributors what it keeps

## Work

Record the decision with `flai adr new` and `--commit`, which writes the ADR and its index and adds the file to the story's touches. Name the alternatives: a rule to put each project rule in the convention file of its topic, which makes the conflict rarer but keeps it; one file per rule, which moves the conflict to the index in `design/conventions/README.md`; and a merge driver of the project's own, which needs git configuration in each clone. Add a line under `## Decisions` in `design/system/overview.md` that links the ADR.

Add a project addition to `design/conventions/git.md`, below the marker: union keeps both sides of any change to a convention file, so two stories that reword one rule get both wordings with no conflict. After a sync that brings main's changes to a convention file the story changed, read the file and keep one wording and one `updated` line.

Say the same in `docs/contributors/index.md`, and that `.gitattributes` comes from the template: when `flai upgrade` reports it as a conflict, keep the project's file or carry the line over.

It waits for T-0222, whose test shows what union keeps.

## Done when

- The ADR is written and linked from `design/system/overview.md`.
- `design/conventions/git.md` and `docs/contributors/index.md` say what union keeps and what to check after a sync.
- The markdown lint and `flai check --strict` pass.

## Notes
