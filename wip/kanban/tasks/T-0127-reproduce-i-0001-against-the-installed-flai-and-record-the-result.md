---
id: T-0127
type: task
nature: research
title: Reproduce I-0001 against the installed flai and record the result
status: done
parent: S-0026
owner: alex
created: 2026-12-06T08:31:15Z
updated: 2026-12-06T22:48:22Z
transitions:
  - to: ready
    at: 2026-12-06T22:45:31Z
    by: agent-S-0026
  - to: in-progress
    at: 2026-12-06T22:45:31Z
    by: agent-S-0026
  - to: done
    at: 2026-12-06T22:48:22Z
    by: agent-S-0026
stream: S-0026
tags: [docs]
usage:
  source: log
  seconds: 171
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 38
      output: 10899
      cache_read: 2484046
      cache_write: 53099
      cost: 0.5699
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

I-0001 does not reproduce on the installed flai 1.115.15. The convention note is not needed.

All calls ran on a scratch clone under the worktree's git-ignored `bin/S-0026/`, so no scratch epic reached the board and none needed cancelling. flai 1.71.0, the newest release on the day of the report, was installed there too, signature checked; the installed flai was not replaced.

| Setup, `item_new` of an epic with a body | flai 1.71.0 | flai 1.115.15 |
|---|---|---|
| E-0002's body, topics, and touches; server started before `client-elixir` was registered | refused, the three `doc.topic` findings of I-0001 | created |
| The same, server started after | created | created |
| Older server, touches only | created | created |
| Older server, a new topic only | refused | created |
| An unrelated `doc.topic` finding already in the tree, a new topic only | refused | created |

- `touches` was not the trigger. A topic new to the project was: E-0002 had `topics: [release, ci, github]`.
- The findings were already there for a server that did not know `client-elixir`, which S-0001's acceptance registered 7 minutes before the report. That is why `flai check --strict` from a fresh process was clean.
- The finding's message lists every known topic, so a new topic changes it. Inferred from the behaviour, not read in flai's source: 1.71.0 matched findings by that text and took the old ones for new.
- `flai epic new` succeeded as the workaround because without `--body-stdin` it runs no check.
- Seen on the way, on 1.115.15: `flai epic new --touches` and `item_new` write touches on an epic, `flai check` passes it, and `flai edit` then refuses to change or clear them. Recorded as its own issue.
