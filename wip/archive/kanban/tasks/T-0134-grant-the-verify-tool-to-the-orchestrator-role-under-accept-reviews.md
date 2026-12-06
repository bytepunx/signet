---
id: T-0134
type: task
nature: remediation
title: Grant the verify tool to the orchestrator role under accept_reviews
status: done
parent: S-0025
owner: alex
created: 2026-12-06T08:31:42Z
updated: 2026-12-06T22:38:56Z
transitions:
  - to: ready
    at: 2026-12-06T22:38:45Z
    by: agent-S-0025
  - to: in-progress
    at: 2026-12-06T22:38:45Z
    by: agent-S-0025
  - to: done
    at: 2026-12-06T22:38:56Z
    by: agent-S-0025
stream: S-0025
tags: [flai, roles]
touches: [design/workflows/roles/orchestrator.md]
usage:
  source: log
  seconds: 11
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 583
      cache_read: 354148
      cache_write: 4846
      cost: 0.0606
---
# T-0134 Grant the verify tool to the orchestrator role under accept_reviews

## Work

In `design/workflows/roles/orchestrator.md`, in the `permissions` entry whose `setting` is `orchestration.permissions.accept_reviews`, change `tools: [queue_add]` to `tools: [queue_add, verify]`. Leave `definition.tools`, which already lists `mcp__flai__verify`, and the prompt as they are: the prompt tells the orchestrator to run the `verify` tool while `accept_reviews` is on, and the finding (I-0014) is that no rule grants it.

Run `flai check` from the story's worktree. It must print no `roles.definition` finding for `design/workflows/roles/orchestrator.md`. If it still refuses `verify`, read its message, try the form it names (for example `{call: verify, when: ...}` or `verify` in the role's own `tools:` list), and say in the story's Notes which one passed and why.

The file is a copy of flai's template (commit 8e371d0), so a later template update may rewrite it and bring the finding back. Say so in this task's Notes when you close it.

Bump `updated` in the file's front matter.

## Done when

- `verify` is in the `accept_reviews` permission's `tools` in `design/workflows/roles/orchestrator.md`.
- `flai check` prints no `roles.definition` finding.
- `flai role definition orchestrator` still lists `mcp__flai__verify` in its tools.
- The markdown lint passes.

## Notes
