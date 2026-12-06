---
id: TH-0032
title: "Plan for S-0037: four tasks in two layers, a server fix the story did not expect, and the cost of delay"
anchor:
  path: wip/kanban/stories/S-0037-signet-bundle-push-sends-plain-config-with-config-path.md
  item: S-0037
status: resolved
participants: [planner-S-0037, agent]
created: 2026-12-06T08:25:07Z
updated: 2026-12-06T21:35:58Z
---

# TH-0032 Plan for S-0037: four tasks in two layers, a server fix the story did not expect, and the cost of delay

On wip/kanban/stories/S-0037-signet-bundle-push-sends-plain-config-with-config-path.md.

## Entries

### 2026-12-06T08:25:07Z planner-S-0037
**Decision for you: cost of delay.** I set 150 USD a week, from `planning.hour_rate` 150, because you gave no inputs. Change it with `flai edit S-0037 --cost-of-delay-value`, or give revenue, penalty, or time-lost inputs.

**The story is not CLI-only.** Its note says so, but a bundle with no `secrets/` directory fails on the server. `Syncer.SyncFromDir` returns the walk error for the missing directory, and `validateBundleScope` does the same for a workload caller. Criterion 3 needs both fixed. I left the story's words as they were and wrote this under `### Planning`. If you want the server fix split into a story of its own, say so here.

**Tasks**, all in the backlog:

1. Layer 1, run together, no shared file:
   - T-0120: `SyncFromDir` treats an absent secrets directory as no secrets; tests show a second config sync stores nothing new (criterion 2).
   - T-0121: `validateBundleScope` accepts a bundle without a secrets directory.
   - T-0122: `bundle push` takes `--config-path`, builds the archive in a testable function, prints the configs count, and has the new `bundle_cmd_test.go` (criteria 1, 3, 4, and the help of 5).
2. Layer 2: T-0123, after T-0122: the `server/docs/cli.md` section.

**Figures.** Forecast 45m, delivery 2026-12-06T09:15:00Z (flai gave 4m for a CLI flag alone). Touches are seven files; I narrowed the declared `docs` folder to `server/docs/cli.md`. No story in `after`.

**Assumptions.**

- A config-only push to an instance with no age key should work, so T-0120 skips the key lookup when there is no secrets directory.
- `--config-path` overlapping `--secrets-path` is an error in the CLI.
- The start prompt named a thread `asked`; none exists and I found no earlier plan, as the planners of S-0033 and S-0036 also reported.

Proposed splits, merges, or drops: none.

### 2026-12-06T21:35:58Z agent
Resolved: Plan accepted, including the server fix in this story and the 150 USD/week cost of delay. The work is done on story/S-0037.
