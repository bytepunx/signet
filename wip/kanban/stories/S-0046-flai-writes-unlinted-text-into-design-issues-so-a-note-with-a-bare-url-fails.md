---
id: S-0046
type: story
nature: remediation
title: flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later
status: backlog
owner: alex
created: 2026-12-07T20:18:41Z
updated: 2026-12-07T23:09:14Z
transitions: []
tags: [ci, scripts, docs]
topics: [ci, testing]
touches: [scripts/lint-md.sh, scripts/test-lint-md.sh, scripts/README.md, design/tech/markdownlint.md, docs/contributors/index.md, design/issues/I-0036-flai-writes-unlinted-text-into-design-issues-so-a-note-with-a-bare-url-fails.md, design/issues/summary.md]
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
      seconds: 5541
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 251
          output: 22272
          cache_read: 21547674
          cache_write: 97257
          cost: 2.767
    - kind: orchestrator
      seconds: 155
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 81
          output: 659
          cache_read: 2024476
          cache_write: 411598
          cost: 1.5726
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: orchestrator
    at: 2026-12-07T20:21:31Z
  value: 25
  by: planner-S-0046
  at: 2026-12-07T20:21:43Z
forecast:
  duration: 15m
  delivery: 2026-12-07T23:30:00Z
  basis: "Its own forecast of 15m; 1st in the pull order with an in-progress limit of 4, with nothing ahead of it."
  by: flai
  at: 2026-12-07T23:09:04Z
finalized:
  by: alex
  at: 2026-12-07T23:09:14Z
---
# S-0046 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later

## Goal

This story remediates [I-0036](../../../design/issues/I-0036-flai-writes-unlinted-text-into-design-issues-so-a-note-with-a-bare-url-fails.md), "flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0036 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0036 is closed with `flai issue close I-0036 --reason` saying what fixed it

## Tasks
- T-0175 The markdown lint leaves out the files flai writes in design/issues
- T-0176 Close I-0036 saying what the lint now leaves out and what stays flai's

## Notes

### Planning

Proposed solution, awaiting the operator on TH-0062: `scripts/lint-md.sh` leaves out the files flai writes in `design/issues`, which are `I-*.md` and `summary.md`. A note then cannot fail the lint, whether it was written on a story branch, in the main checkout, or by `flai verify --record-issues`. flai still writes them unlinted. That is flai's code, in the system-flow repository: `flai/internal/issues` calls nothing of `flai/internal/mdlint`, which already has `Guard` and `QuoteBareURLs` (seen at a90c06e46; this host runs flai 1.115.15).

Touches:

| Touch | From |
|---|---|
| `scripts/lint-md.sh`, `scripts/test-lint-md.sh` | design (`design/tech/markdownlint.md`) and layout |
| `scripts/README.md` | layout: it describes both scripts; also co-change |
| `design/tech/markdownlint.md` | design: it lists what the lint leaves out |
| `docs/contributors/index.md` | layout: it says an issue's notes need backticks |
| `design/issues/I-0036-…`, `design/issues/summary.md` | the second criterion |

No folder touch and no declared touch. `flai touches suggest` had no declared touch to start from. Given the four script and document paths, it listed mostly template-wide commits, none taken but `scripts/README.md`.

No `after`: S-0045, whose lint this changes, is done and on main. S-0044 has since been accepted, and its T-0177 added `.cache` to what both scripts leave out. Keep that exclusion. `design/tech/markdownlint.md` does not name it yet, so T-0175 adds it while it edits that list. S-0048 has also been accepted: the `markdown` and `test-lint-md` tiers now run these two scripts, so the plan holds and `flai test` on the changed paths covers T-0175.

Forecast: 15m, not flai's 33m. flai sizes by seven touches, but two are the issue's bookkeeping and the change is a few lines. S-0045 took 17m over four tasks. flai moves the delivery itself after each acceptance and keeps the 15m.

Cost of delay: 25 USD a week, `flai cod`'s figure, unadjusted. It is 10m of time lost a week at 150 USD an hour. The orchestrator set that input on TH-0062.
