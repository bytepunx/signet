---
id: S-0025
type: story
nature: improvement
title: "flai check finds `roles.definition` outside the story at close-out"
status: done
owner: alex
created: 2026-11-05T19:24:45Z
updated: 2026-12-06T23:14:23Z
transitions:
  - to: ready
    at: 2026-12-06T21:39:21Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-06T22:38:19Z
    by: agent-S-0025
  - to: review
    at: 2026-12-06T22:56:26Z
    by: agent-S-0025
  - to: done
    at: 2026-12-06T23:14:23Z
    by: alex
tags: [flai, roles]
topics: [roles, orchestration]
touches: [design/workflows/roles/orchestrator.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1094
  priced_by: harness
  turns:
    - day: 2026-12-06
      hand_edits: 2
      work: 76
  models:
    - model: claude-sonnet-5-5
      input: 164
      output: 18828
      cache_read: 11435616
      cache_write: 156474
      cost: 1.9581
  strategic:
    - kind: orchestrator
      seconds: 29
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 12
          output: 118
          cache_read: 288401
          cache_write: 76790
          cost: 0.2462
cost_of_delay:
  value: 150
  by: planner-S-0025
  at: 2026-12-06T08:31:34Z
forecast:
  duration: 20m
  delivery: 2026-12-06T23:43:00Z
  basis: "Its own forecast of 20m; 2nd in the pull order with an in-progress limit of 4, behind S-0022, S-0023, S-0038, S-0039 and S-0024."
  by: flai
  at: 2026-12-06T22:20:31Z
finalized:
  by: alex
  at: 2026-12-06T21:37:23Z
---
# S-0025 flai check finds `roles.definition` outside the story at close-out

## Goal

This story remediates [I-0009](../../../design/issues/I-0009-flai-check-finds-roles-definition-outside-the-story-at-close-out.md), "flai check finds `roles.definition` outside the story at close-out". The issue recommends no solution yet: propose one from its instances before building it.

I-0009 is closed: S-0032 fixed its cause, the four copies under `.claude/agents/`. The same finding came back with another cause, recorded as [I-0014](../../../design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md): `design/workflows/roles/orchestrator.md` lists `mcp__flai__verify` in `definition.tools`, which its rules do not grant. This story fixes that one.

## Acceptance criteria
- [x] The cause I-0009 and I-0014 describe no longer occurs: `flai check` reports no `roles.definition` finding, with `flai check` itself as the test that reproduces it
- [x] I-0014 is closed with `flai issue close I-0014 --reason` saying what fixed it

## Tasks
- T-0134 Grant the verify tool to the orchestrator role under accept_reviews
- T-0136 Show flai check is clean of roles.definition and close I-0014

## Notes

### Planning

**Why the words changed.** I-0009 is closed already (S-0032, D-0025), so the story's own criterion 2 could not be done. `flai check` on the main checkout still reports one `roles.definition` error, on `design/workflows/roles/orchestrator.md`, which is I-0014's single instance (S-0035, 2026-11-08). The story was a draft, so I widened the Goal and criteria to take I-0014 in. Put the words back if you want I-0014 in a story of its own.

**Cause.** The role file lists the MCP tool `mcp__flai__verify` in `definition.tools`, and its prompt tells the orchestrator to run it while `accept_reviews` is on. The role's rules grant a tool only if it is a read every agent has, or is in `tools:` or in a permission's `tools:`. `verify` is in none, so `flai check` refuses it. The file came with commit 8e371d0, "chore: update flai template to latest".

**Fix proposed.** Grant `verify` where the prose uses it: add it to the `accept_reviews` permission's `tools`, next to `queue_add`, so only the operator's `orchestration.permissions.accept_reviews` setting allows it. The other choice, removing `mcp__flai__verify` from `definition.tools`, would leave the prompt telling the orchestrator to call a tool it lacks. A template update may rewrite this file, so the task checks `flai check` again after it.

**Touches.**

- Declared: none.
- Layout: `design/workflows/roles/orchestrator.md`, the file the finding names.
- Co-change: `flai touches suggest` from that file listed nothing (1 of 333 commits changed it).
- Design: `design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md`, which `flai issue close` rewrites.
- No folder touch is kept.

**Figures.** Cost of delay 150 USD a week, from `planning.hour_rate` 150 in `system-flow.yaml`, as the planners of S-0028 and S-0037 did, since the operator gave no inputs. Forecast 20m (flai gave 2m).

**Tasks.** The first changes the role file. The second, after it, proves the fix with `flai check` and closes I-0014. No story in `after`.

**Result (2026-12-06, on `story/S-0025`).**

- Before the change, `flai check` reported 1 error: `roles.definition` on `design/workflows/roles/orchestrator.md`.
- After it, `flai check` reports 0 errors and no `roles.*` finding, for the role files or `.claude/agents/`.
- `flai check --strict` also reports no `roles.*` finding. It still exits 1 on 6 `issues.no-story` warnings about other issues, which a story's own check leaves out.
- `flai role definition orchestrator` still lists `mcp__flai__verify`. After `flai role definition --write`, the four links under `.claude/agents/` still point into `.flai-cache/agents/` and resolve.
- The grant has no effect today: `accept_reviews` is not on in `system-flow.yaml`.
- The role file is a copy of flai's template, so a later template update may rewrite it and bring the finding back. The fix belongs upstream in flai's template too, which this repository cannot change.
- The close-out passed at `2f4a714`, and the `s-0025` namespace deployed at that commit. No cluster checks ran: the `checks` host action is off. Neither criterion depends on the cluster.
