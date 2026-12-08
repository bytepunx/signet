---
id: S-0061
type: story
nature: improvement
title: flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch
status: ready
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T02:46:04Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:04Z
    by: alex
tags: []
topics: [flai, issues]
touches: [design/conventions/work-management.md, design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md, design/issues/summary.md]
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
    - kind: planner
      seconds: 17
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 93
          output: 7900
          cache_read: 5528888
          cache_write: 106358
          cost: 1.4524
    - kind: orchestrator
      seconds: 7
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 3
          output: 28
          cache_read: 136197
          cache_write: 17148
          cost: 0.0978
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: flai
    at: 2026-12-07T23:52:34Z
  value: 12.5
  by: planner-S-0061
  at: 2026-12-07T23:55:32Z
forecast:
  duration: 10m
  delivery: 2026-12-08T00:56:00Z
  basis: flai's 7m (80 s per unit over 11 done improvement stories, size 5) raised by 3m for T-0210's two-case reproduction in a scratch clone, and its delivery moved by the same 3m.
  by: planner-S-0061
  at: 2026-12-07T23:55:32Z
finalized:
  by: alex
  at: 2026-12-08T02:45:44Z
---
# S-0061 flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch

## Goal

This story remediates [I-0031](../../../design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md), "flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0031 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0031 is closed with `flai issue close I-0031 --reason` saying what fixed it

## Tasks
- T-0210 Reproduce I-0031 in a scratch clone, with and without flai issue story --autocommit
- T-0212 Add the project rule that keeps a remediated issue on main
- T-0214 Close I-0031, naming the rule and what stays flai's

## Notes

Cost of delay inputs set by flai from I-0031. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T23:56:44Z, 1 day before this story; under one cycle counts as one).

### Planning

Proposed solution: the defect is in flai, whose `flai issue close` reads only the checkout it runs in. system-flow records it as its I-0427, open, with no fix at its head on 2026-12-07. This repository can keep the cause from arising: give `flai issue story` `--autocommit` in the main checkout, and keep D-0051's copy as the fallback. The rule goes in the project additions of `design/conventions/work-management.md`.

Touches:

| Touch | From |
|-------|------|
| `design/conventions/work-management.md` | design: where the project's rule for agents goes |
| `design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md` | design: criterion 2 closes it |
| `design/issues/summary.md` | layout: `flai issue close` regenerates it |

The story declared no touches. The files `flai touches suggest` lists are co-changes of the issues folder, and none is taken. No folder touch, and no `after`: the story reads no other story's output.

Forecast: 10m. `flai forecast` gave 7m from criteria and touches; 3m is added for the scratch reproduction, which neither counts. Delivery is flai's 00:53Z moved by the same 3m.

Cost of delay: 12.50 USD a week, as `flai cod` gave it from the 5m input at 150 USD an hour. It stands: I-0031 has one occurrence.
