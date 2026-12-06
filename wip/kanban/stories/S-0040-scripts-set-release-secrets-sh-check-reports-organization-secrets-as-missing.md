---
id: S-0040
type: story
nature: remediation
title: scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets
status: in-progress
owner: alex
created: 2026-12-06T21:16:16Z
updated: 2026-12-06T23:22:51Z
transitions:
  - to: ready
    at: 2026-12-06T23:06:31Z
    by: alex
  - to: in-progress
    at: 2026-12-06T23:19:54Z
    by: agent-S-0040
tags: [release, scripts]
topics: [release, ci]
touches: [scripts/set-release-secrets.sh, scripts/test-set-release-secrets.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", docs/operators/release.md, design/system/release.md, design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md, design/issues/summary.md, design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 177
  estimated: true
  priced_by: estimate
  turns:
    - day: 2026-12-06
      ceremony: 1
      hand_edits: 1
      work: 17
  models:
    - model: claude-sonnet-5-5
      input: 54
      output: 227
      cache_read: 2898254
      cache_write: 157309
      cost: 0.9918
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
      seconds: 173
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 64
          output: 483
          cache_read: 2270128
          cache_write: 269029
          cost: 1.7126
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: flai
    at: 2026-12-06T21:16:16Z
  value: 12.5
  by: planner-S-0040
  at: 2026-12-06T21:39:23Z
forecast:
  duration: 25m
  delivery: 2026-12-06T23:54:00Z
  basis: "Its own forecast of 25m; 1st in the pull order with an in-progress limit of 4, behind S-0022."
  by: flai
  at: 2026-12-06T23:19:48Z
finalized:
  by: alex
  at: 2026-12-06T23:06:30Z
---
# S-0040 scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets

## Goal

This story remediates [I-0019](../../../design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md), "scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets". The issue recommends no solution yet: propose one from its instances before building it.

It also fixes the same script's `set` mode, which stores the one character `-` as each secret's value, as the operator agreed on TH-0046. Do not run `set` against a real repository until that fix lands.

## Acceptance criteria
- [x] The cause I-0019 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0019 is closed with `flai issue close I-0019 --reason` saying what fixed it
- [x] `scripts/set-release-secrets.sh set` stores each secret's value from its environment variable, not `-`, with a test that reproduces the fault

## Tasks
- T-0142 Count organization secrets shared with the repository in set-release-secrets.sh check, with a test and the docs
- T-0143 Confirm check against bytepunx/signet and close I-0019
- T-0146 Make set-release-secrets.sh set store each secret's value, not a hyphen, with a test

## Notes

Cost of delay inputs set by flai from I-0019. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T08:51:48Z, 0.5 days before this story; under one cycle counts as one).

### Planning

Proposed solution for `check`, from the instance of I-0019 and D-0037: it also reads `repos/<repo>/actions/organization-secrets`, and a name in that list or in the repository's own is present. A failed call is an error, never `missing`. On 2026-12-06 the repository listed no secrets of its own, and the organization shared every managed name but `NUGET_USER`. With the fix, `check` would then report only `NUGET_USER` as missing.

Solution for `set`, added on TH-0046: drop `--body -` from `gh secret set`. gh 2.86.0 reads standard input only when `--body` is not given.

Tasks and layers: T-0142, then T-0146, then T-0143. T-0146 waits for the test file T-0142 writes, and both change the script. T-0143 runs the script both change.

Touches, by where each came from:

| Touch | From |
|-------|------|
| `scripts/set-release-secrets.sh` | design: I-0019 and D-0037 name it |
| `scripts/test-set-release-secrets.sh` | layout: new test beside the script, for criteria 1 and 3 |
| `scripts/test.sh` | layout: runs the script tests |
| `scripts/README.md` | layout: lists every script |
| `.github/workflows/system-flow-check.yml` | layout: runs the script test S-0028 added to CI |
| `docs/operators/release.md` | design: D-0037 names it, and it tells the operator to run `check` |
| `design/system/release.md` | co-change (3 of 8 commits at the first plan) and design: it says the credentials are secrets of the repository |
| `design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md` | layout: criterion 2 closes the issue |
| `design/issues/summary.md` | layout: `flai issue close` rewrites it |

The `set` fix adds no touch. The paths `flai touches suggest` listed on the second plan change with these files for other work, so none was added.

No folder touch. No `after`: the story reads no other story's output.

Figures:

- Forecast duration 25m, as `flai forecast` gives it for three criteria and nine touches. It also fits S-0028, which added a script test, wired it into `test.sh` and CI, and updated the same docs in 2093 s of agent time, with four tasks to this story's three.
- Forecast delivery is flai's, from the pull order. The story is a draft, so a late finalization moves it.
- Cost of delay 12.50 USD a week, as `flai cod` gives it: 5m a week at 150 USD an hour. It stands. The `set` fault has no figure of the operator's, so none was added for it.

### For the reviewer

- `NUGET_USER` is in neither the repository's list nor the organization's, so `check` still reports it `missing` and exits 1. `release-client-csharp.yml` reads it. Setting it is the operator's.
- `set` writes repository secrets, which override the organization secret of the same name. It was run only against a fake `gh`.
- No kluster deploy was made. The branch changes only scripts, a workflow, and documents, so a deploy would check nothing here and would take one of the two agent namespaces (I-0027).
- The `set-release-secrets.sh` row of `scripts/README.md` is left as it was, because it sits next to lines S-0034 changes. The test's row says what `check` counts.
