---
id: S-0048
type: story
nature: improvement
title: flai test runs the whole suite for a markdown-only change, because the manifest declares no tests
status: backlog
owner: alex
created: 2026-12-07T21:27:23Z
updated: 2026-12-07T21:38:56Z
transitions: []
tags: [ci, scripts, docs]
topics: [testing, scripts, ci]
touches: [system-flow.yaml, scripts/test-tiers.sh, scripts/test.sh, ".github/workflows/system-flow-check.yml", scripts/README.md, docs/contributors/index.md, design/tech/markdownlint.md, design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md, design/issues/summary.md]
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
      seconds: 80
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 69
          output: 13800
          cache_read: 5524918
          cache_write: 96280
          cost: 1.7264
    - kind: orchestrator
      seconds: 44
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 20
          output: 210
          cache_read: 616629
          cache_write: 85926
          cost: 0.4502
cost_of_delay:
  inputs:
    time_lost_per_cycle: 9m
    by: flai
    at: 2026-12-07T21:27:23Z
  value: 22.5
  by: planner-S-0048
  at: 2026-12-07T21:31:24Z
forecast:
  duration: 30m
  delivery: 2026-12-07T22:10:00Z
  basis: "flai forecast gave 7m (36 s a unit over 3 improvement stories, size 11); raised to 30m for a new test script, about 25 tiers, and a flai test --all run of the whole suite, against 16 to 17m for the smaller S-0040 and S-0045. Delivery adds the 23m to flai's 21:45Z and assumes the draft is finalized and pulled at once."
  by: planner-S-0048
  at: 2026-12-07T21:31:24Z
finalized:
  by: alex
  at: 2026-12-07T21:38:56Z
---
# S-0048 flai test runs the whole suite for a markdown-only change, because the manifest declares no tests

## Goal

This story remediates [I-0025](../../../design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md), "flai test runs the whole suite for a markdown-only change, because the manifest declares no tests". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0025 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0025 is closed with `flai issue close I-0025 --reason` saying what fixed it

## Tasks
- T-0182 The manifest declares a test tier per script, selected by the paths that script reads
- T-0183 make test and the CI check job run the tier test
- T-0184 The contributors guide and the scripts README say which tests a change runs
- T-0185 Close I-0025 saying which tiers now select a change

## Notes

Cost of delay inputs set by flai from I-0025. time_lost_per_cycle 9m: 3m per occurrence × 3 occurrences ÷ 1 cycle of 168h (first reported 2026-12-06T22:46:49Z, 0.9 days before this story; under one cycle counts as one).

### Planning

Proposed solution: declare `tests` in `system-flow.yaml`, with `flai manifest set tests=<JSON>`. One tier runs the markdown lint, one runs each script test, and one runs each component, each selected by the paths its script reads. `scripts/test.sh` stays the whole suite for `make test`. A new `scripts/test-tiers.sh` runs the real `flai test` selection in a scratch repository, which reproduces I-0025. It also fails when a script of `test.sh` or a sub-project has no tier, since a declared `tests` replaces the default tier and a gap would otherwise go unnoticed.

Touches:

| Touch | From |
|---|---|
| `system-flow.yaml` | design: I-0025 and D-0047 name it |
| `scripts/test-tiers.sh` | layout: new, beside the other script tests |
| `scripts/test.sh` | design (D-0047) and layout |
| `.github/workflows/system-flow-check.yml` | co-change (24% with the two seeds) and layout |
| `scripts/README.md` | co-change (38%) |
| `docs/contributors/index.md` | co-change (14%) and design |
| `design/tech/markdownlint.md` | design: it lists what runs the lint |
| `design/issues/I-0025-…`, `design/issues/summary.md` | the second criterion |

The story declared no touch, so `flai touches suggest` was seeded with `system-flow.yaml` and `scripts/test.sh`. No folder touch.

No `after`: no open story writes anything this one reads. S-0046 changes what `scripts/lint-md.sh` leaves out, and the `markdown` tier calls that script either way. The two change some of the same documents, which a trial merge judges.

Forecast: 30m, not `flai forecast`'s 7m. Its figure rests on three improvement stories and counts only criteria and touches. This one writes a test script and about 25 tiers, and runs the whole suite once. S-0045 and S-0040, both smaller, took 17m and 16m.

Cost of delay: 22.50 USD a week, `flai cod`'s figure, unadjusted. It is 9m of time lost a week at 150 USD an hour. I-0025 records one run of 7m26s against its 3m per occurrence, so the figure may be low. The input is not the planner's to change.
