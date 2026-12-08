---
id: T-0211
type: task
nature: remediation
title: Show on a scratch clone whether the installed flai still has I-0026
status: done
parent: S-0058
owner: alex
created: 2026-12-07T23:55:13Z
updated: 2026-12-08T03:52:43Z
transitions:
  - to: ready
    at: 2026-12-08T03:51:22Z
    by: agent-S-0058
  - to: in-progress
    at: 2026-12-08T03:51:22Z
    by: agent-S-0058
  - to: done
    at: 2026-12-08T03:52:43Z
    by: agent-S-0058
stream: S-0058
tags: [flai]
usage:
  source: log
  seconds: 81
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 17
      output: 5109
      cache_read: 937376
      cache_write: 34317
      cost: 0.2821
---
# T-0211 Show on a scratch clone whether the installed flai still has I-0026

## Work

First layer: it waits for no task.

1. Read `flai version`, and what the newest release changed under `flai/` in system-flow.
2. On a scratch clone under the worktree's git-ignored `bin/S-0058/`, never on the real board, run the calls I-0026 names, and try to clear the touches.
3. Write each call and its result in this task's Notes, then remove the clone.

No signet test fits: no tier here covers flai (D-0045).

## Done when

- This task's Notes hold the flai version and each call with its result.
- The scratch clone is gone.

## Notes

flai 1.115.16 (commit 4b8861bd8). Its only change under `flai/` since 1.115.15 is `ee0764f45`, for system-flow's S-0882, about the checks log. The defect is still there.

Run on a scratch clone of `main` at `b48e94c` with its `origin` removed, 2026-12-08:

| Call | Result |
|------|--------|
| `flai epic new "…" --touches design/issues/summary.md` | exit 0; E-0005 written with `touches` |
| MCP `item_new`, type epic with `touches`, to a `flai mcp` started in the clone | E-0006 written with `touches` |
| `flai edit E-0005 --touches README.md` | refused: `E-0005 is an epic; touches belong to stories and tasks` |
| `flai edit E-0005 --touches ""` | refused, same words |
| `flai touches E-0005 --remove design/issues/summary.md` | refused, same words |
| `flai check --strict` | no finding on E-0005 |
| Delete the `touches:` line of E-0005's file by hand, then `flai check --strict` and `flai edit E-0005 --title "…"` | no finding on E-0005; the edit exits 0 |
