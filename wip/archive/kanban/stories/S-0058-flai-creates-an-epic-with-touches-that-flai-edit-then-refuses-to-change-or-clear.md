---
id: S-0058
type: story
nature: remediation
title: flai creates an epic with touches that flai edit then refuses to change or clear
status: done
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T05:35:29Z
transitions:
  - to: ready
    at: 2026-12-08T03:51:06Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-08T03:51:11Z
    by: agent-S-0058
  - to: review
    at: 2026-12-08T03:54:02Z
    by: agent-S-0058
  - to: done
    at: 2026-12-08T05:35:29Z
    by: alex
tags: []
topics: [flai, issues]
touches: [design/issues/I-0026-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md, design/issues/summary.md, design/conventions/work-management.md, design/issues/I-0044-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 176
  priced_by: harness
  turns:
    - day: 2026-12-08
      hand_edits: 1
      work: 30
  models:
    - model: claude-sonnet-5-5
      input: 70
      output: 21633
      cache_read: 3969336
      cache_write: 145316
      cost: 1.1947
  strategic:
    - kind: planner
      seconds: 10512
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 1187
          output: 41978
          cache_read: 107426710
          cache_write: 313210
          cost: 20.016
    - kind: orchestrator
      seconds: 67
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 28
          output: 209
          cache_read: 986602
          cache_write: 141635
          cost: 0.7275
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
  delivery: 2026-12-08T06:18:00Z
  basis: "Its own forecast of 10m; 3rd in the pull order with an in-progress limit of 4, behind S-0052 and S-0053."
  by: flai
  at: 2026-12-08T03:46:28Z
finalized:
  by: alex
  at: 2026-12-08T03:47:44Z
---
# S-0058 flai creates an epic with touches that flai edit then refuses to change or clear

## Goal

This story remediates [I-0026](../../../design/issues/I-0026-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md), "flai creates an epic with touches that flai edit then refuses to change or clear". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0026 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0026 is closed with `flai issue close I-0026 --reason` saying what fixed it

## Tasks
- T-0211 Show on a scratch clone whether the installed flai still has I-0026
- T-0213 Close I-0026, naming the rule and what stays flai's
- T-0226 Add the project rule that an epic takes no touches

## Notes

### Result

Written by `agent-S-0058` on 2026-12-08. **flai is not fixed.** The installed 1.115.16 still has I-0026 (T-0211's Notes).

This story did not wait for a fix, as the planning note below proposed. It took the route of D-0063: a project rule in `design/conventions/work-management.md`, and I-0026 closed naming what stays flai's.

The limit of criterion 1, which is ticked:

- The cause does not arise here only while the rule is followed. flai still writes `touches` on a new epic when asked to, and the rule reaches no person who has not read it.
- An epic that has them can be cleared only by hand.
- No test reproduces it: no test tier here covers flai.

Left for the operator: record the flai change in system-flow. It would make `flai epic new --touches` and the MCP `item_new` refuse `touches` on an epic, as `flai edit` does, and let an edit clear them.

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
- Delivery: flai replans it as the pull order moves. No such date counts the wait for a flai release.
- Cost of delay 5.00 USD a week: `flai cod` on `time_lost_per_cycle: 2m` at 150 USD an hour, one cycle a week. The orchestrator set that input on TH-0075. Not adjusted.

No `after`: the story reads no other signet story's output.
