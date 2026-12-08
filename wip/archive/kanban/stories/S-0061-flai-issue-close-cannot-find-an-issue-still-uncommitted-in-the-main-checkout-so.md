---
id: S-0061
type: story
nature: improvement
title: flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch
status: done
owner: alex
created: 2026-12-07T23:52:34Z
updated: 2026-12-08T03:46:27Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:04Z
    by: alex
  - to: in-progress
    at: 2026-12-08T03:12:53Z
    by: agent-S-0061
  - to: review
    at: 2026-12-08T03:17:08Z
    by: agent-S-0061
  - to: done
    at: 2026-12-08T03:46:27Z
    by: alex
tags: []
topics: [flai, issues]
touches: [design/conventions/continuous-improvement.md, design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md, design/issues/summary.md, design/issues/I-0044-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 260
  priced_by: harness
  turns:
    - day: 2026-12-08
      hand_edits: 1
      work: 38
  models:
    - model: claude-sonnet-5-5
      input: 86
      output: 31428
      cache_read: 5266732
      cache_write: 158747
      cost: 1.4761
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
      seconds: 23
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 12
          output: 126
          cache_read: 334807
          cache_write: 84002
          cost: 0.2695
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
  delivery: 2026-12-08T05:29:00Z
  basis: "Its own forecast of 10m; 1st in the pull order with an in-progress limit of 4, with nothing ahead of it."
  by: flai
  at: 2026-12-08T03:12:49Z
finalized:
  by: alex
  at: 2026-12-08T02:45:44Z
---
# S-0061 flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch

## Goal

This story remediates [I-0031](../../../design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md), "flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0031 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0031 is closed with `flai issue close I-0031 --reason` saying what fixed it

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

### Result

**Criterion 1 holds only where the new rule is followed.** flai is unchanged: on 1.115.16, `flai issue close` still answers `not found` for an issue the main checkout has not committed. It is ticked on the plan approved on TH-0077, after which the story was finalized. Untick it if only a fix in flai will do.

The rules are in the project additions of `design/conventions/continuous-improvement.md`, not `work-management.md` as planned above: the baseline rules for these commands are there, and `work-management.md` conflicted with S-0059 and S-0062.

Verified in scratch clones: without `--autocommit` the close failed as I-0031 says; with it, the close worked; the byte-identical copy also closed. No repository test: no test tier here covers flai (D-0045).

No kluster deploy: `scripts/kluster-needed.sh` exited 1, and no criterion needs a running system.
