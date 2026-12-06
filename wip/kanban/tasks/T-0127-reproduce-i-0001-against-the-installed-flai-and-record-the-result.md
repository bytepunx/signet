---
id: T-0127
type: task
nature: research
title: Reproduce I-0001 against the installed flai and record the result
status: backlog
parent: S-0026
owner: alex
created: 2026-12-06T08:31:15Z
updated: 2026-12-06T08:31:18Z
transitions: []
stream: S-0026
tags: [docs]
---
# T-0127 Reproduce I-0001 against the installed flai and record the result

## Work

Call the MCP `item_new` with type `epic`, a throwaway title, and a `touches` list naming one file, on the installed flai (`flai version`). A refusal writes nothing. Record in the task's Notes whether it refused, the findings it named, and whether `flai check --strict` was clean on the same tree. If it created the epic, the defect no longer reproduces: cancel the scratch epic with `flai move <id> cancelled --reason`.

When it still refuses, also run `flai epic new "<title>"` and then `flai edit <epic> --touches <file>`, and record the message `flai edit` gives. The issue says it names the real rule, that touches belong to stories and tasks.

The flai source is not in this repository, so the task changes no code. Write the result so the next task can choose between the convention note and a note that the installed flai fixed it.

## Done when

- The task's Notes state the installed flai version, the call made, the findings returned, and whether I-0001 still reproduces.
- A scratch epic the call created, if any, is cancelled.

## Notes
