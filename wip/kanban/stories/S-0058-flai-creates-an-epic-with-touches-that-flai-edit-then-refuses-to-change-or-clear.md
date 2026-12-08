---
id: S-0058
type: story
nature: remediation
title: flai creates an epic with touches that flai edit then refuses to change or clear
status: backlog
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-07T23:59:03Z
transitions: []
tags: []
topics: [flai, issues]
touches: [design/issues/I-0026-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: orchestrator
      seconds: 7
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 4
          output: 33
          cache_read: 143568
          cache_write: 16247
          cost: 0.1019
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 2m
    by: orchestrator
    at: 2026-12-07T23:58:50Z
  value: 5
  by: planner-S-0058
  at: 2026-12-07T23:59:03Z
forecast:
  duration: 10m
  delivery: 2026-12-08T00:58:00Z
  basis: "flai's 8m raised to S-0026's 570 s, the closest precedent; the delivery assumes a flai release with the fix, which does not exist yet, so it is the earliest date."
  by: planner-S-0058
  at: 2026-12-07T23:55:06Z
---
# S-0058 flai creates an epic with touches that flai edit then refuses to change or clear

## Goal

This story remediates [I-0026](../../../design/issues/I-0026-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md), "flai creates an epic with touches that flai edit then refuses to change or clear". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0026 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0026 is closed with `flai issue close I-0026 --reason` saying what fixed it

## Tasks
- T-0211 Show on a scratch clone that the installed flai no longer shows I-0026
- T-0213 Close I-0026 with the flai release that fixed it

## Notes

### Planning

Written by `planner-S-0058` on 2026-12-07.

What I found:

- The defect is in flai, whose code is in the system-flow repository. `flai/internal/itemedit/itemedit.go` and `flai/cmd/touches.go` refuse `touches` on an epic. Creating one does not.
- The installed flai 1.115.15 is the newest release, and system-flow's `main` changes nothing under `flai/` since its tag. The defect is not fixed yet.
- No open epic here carries `touches`. Archived E-0001 and E-0003 do, and nothing needs to change them.

Proposed solution, since I-0026 recommends none:

- In system-flow: `flai epic new --touches` and the MCP `item_new` refuse `touches` on an epic, as `flai edit` does, and an edit may clear them from an epic that has them.
- In signet: once that is released and installed, show the defect is gone and close I-0026. No signet code changes and no signet test fits (D-0045).

The story can be worked only after that release. Whether to wait for it is the operator's decision on TH-0075, where the orchestrator also recommends waiting. Do not finalize this draft before the release is installed here.

Touches:

| Touch | From |
|-------|------|
| `design/issues/I-0026-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md` | design: the goal and criterion 2 name it |
| `design/issues/summary.md` | layout: `flai issue close` regenerates it |

`flai touches suggest` listed only other issue files, which other stories' closes changed together. None is taken. No folder touch is kept.

Figures:

- Forecast 10m: `flai forecast` gave 8m. S-0026, which reproduced a flai defect on a scratch clone and closed its issue, took 570 s.
- Delivery 2026-12-08T00:58:00Z: flai's figure plus the 2m. It does not count the wait for a flai release.
- Cost of delay 5.00 USD a week: `flai cod` on `time_lost_per_cycle: 2m` at 150 USD an hour, one cycle a week. The orchestrator set that input on TH-0075. Not adjusted.

No `after`: the story reads no other signet story's output.
