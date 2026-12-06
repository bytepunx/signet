---
id: S-0040
type: story
nature: remediation
title: scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets
status: backlog
owner: alex
created: 2026-12-06T21:16:16Z
updated: 2026-12-06T21:39:24Z
transitions: []
tags: [release, scripts]
topics: [release, ci]
touches: [scripts/set-release-secrets.sh, scripts/test-set-release-secrets.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", docs/operators/release.md, design/system/release.md, design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md, design/issues/summary.md]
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
      seconds: 129
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 44
          output: 194
          cache_read: 1679229
          cache_write: 118213
          cost: 0.0846
        - model: claude-sonnet-5-5
          input: 60
          output: 18151
          cache_read: 2057443
          cache_write: 257559
          cost: 1.058
    - kind: orchestrator
      seconds: 44
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 14
          output: 97
          cache_read: 424239
          cache_write: 61519
          cost: 0.3362
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: flai
    at: 2026-12-06T21:16:16Z
  value: 12.5
  by: planner-S-0040
  at: 2026-12-06T21:39:23Z
forecast:
  duration: 20m
  delivery: 2026-12-06T23:07:00Z
  basis: "Its own forecast of 20m; 9th in the pull order with an in-progress limit of 4, behind S-0033, S-0036, S-0037, S-0039, S-0022, S-0023, S-0024, S-0025, S-0038, S-0026, S-0030 and S-0034."
  by: flai
  at: 2026-12-06T21:39:24Z
---
# S-0040 scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets

## Goal

This story remediates [I-0019](../../../design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md), "scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0019 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0019 is closed with `flai issue close I-0019 --reason` saying what fixed it

## Tasks
- T-0142 Count organization secrets shared with the repository in set-release-secrets.sh check, with a test and the docs
- T-0143 Confirm check against bytepunx/signet and close I-0019

## Notes

Cost of delay inputs set by flai from I-0019. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T08:51:48Z, 0.5 days before this story; under one cycle counts as one).

### Planning

Proposed solution, from the instance of I-0019 and D-0037: `check` also reads `repos/<repo>/actions/organization-secrets`, and a name in that list or in the repository's own is present. A failed call is an error, never `missing`. On 2026-12-06 the repository listed no secrets of its own, and the organization shared every managed name but `NUGET_USER`. With the fix, `check` would then report only `NUGET_USER` as missing.

Out of scope, and proposed to the operator on the plan's thread: `set` passes `--body -` to `gh secret set`, which stores the one character `-` instead of the value.

Touches, by where each came from:

| Touch | From |
|-------|------|
| `scripts/set-release-secrets.sh` | design: I-0019 and D-0037 name it |
| `scripts/test-set-release-secrets.sh` | layout: new test beside the script, for criterion 1 |
| `scripts/test.sh` | layout: runs the script tests |
| `scripts/README.md` | layout: lists every script |
| `.github/workflows/system-flow-check.yml` | layout: runs the script test S-0028 added to CI |
| `docs/operators/release.md` | design: D-0037 names it, and it tells the operator to run `check` |
| `design/system/release.md` | co-change (3 of 8 commits) and design: it says the credentials are secrets of the repository |
| `design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md` | layout: criterion 2 closes the issue |
| `design/issues/summary.md` | layout: `flai issue close` rewrites it |

No folder touch. No `after`: the story reads no other story's output.

Figures:

- Forecast duration 20m, adjusted from flai's 12m. S-0028 added a script test, wired it into `test.sh` and CI, and updated the same docs in 2093 s of agent time. This story has two tasks to its four.
- Forecast delivery 2026-12-06T23:02:00Z: flai's 22:54 from the pull order, plus the 8m added to the duration. The story is a draft, so a late finalization moves it.
- Cost of delay 12.50 USD a week, as `flai cod` gives it: 5m a week at 150 USD an hour. It stands.
