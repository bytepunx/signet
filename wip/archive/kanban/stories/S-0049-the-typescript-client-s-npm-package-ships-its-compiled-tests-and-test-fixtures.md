---
id: S-0049
type: story
nature: remediation
title: The TypeScript client's npm package ships its compiled tests and test fixtures, because package.json publishes all of dist
status: done
owner: alex
created: 2026-12-07T21:27:23Z
updated: 2026-12-07T22:06:45Z
transitions:
  - to: ready
    at: 2026-12-07T21:30:41Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-07T21:30:51Z
    by: agent-S-0049
  - to: review
    at: 2026-12-07T21:52:42Z
    by: agent-S-0049
  - to: done
    at: 2026-12-07T22:06:45Z
    by: alex
tags: [client-typescript]
topics: [release]
touches: [client-typescript/package.json, client-typescript/src/package.test.ts, design/system/release.md, design/issues/I-0035-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md, design/issues/summary.md, design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1315
  priced_by: harness
  turns:
    - day: 2026-12-07
      ceremony: 1
      work: 25
  models:
    - model: claude-sonnet-5-5
      input: 70
      output: 14086
      cache_read: 3614861
      cache_write: 138584
      cost: 1.0382
  strategic:
    - kind: planner
      seconds: 147
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 30
          output: 91
          cache_read: 1152026
          cache_write: 132070
          cost: 0.0631
        - model: claude-sonnet-5-5
          input: 100
          output: 15295
          cache_read: 6668363
          cache_write: 127979
          cost: 1.9081
    - kind: orchestrator
      seconds: 70
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 37
          output: 328
          cache_read: 1017442
          cache_write: 140458
          cost: 0.746
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: orchestrator
    at: 2026-12-07T21:30:13Z
  value: 12.5
  by: planner-S-0049
  at: 2026-12-07T21:30:22Z
forecast:
  duration: 20m
  delivery: 2026-12-07T22:00:00Z
  basis: flai's 26m from 4 done remediation stories in the medium band, cut to 20m because the fix is two entries in package.json, one new test, and three small record edits.
  by: planner-S-0049
  at: 2026-12-07T21:29:18Z
finalized:
  by: alex
  at: 2026-12-07T21:27:59Z
---
# S-0049 The TypeScript client's npm package ships its compiled tests and test fixtures, because package.json publishes all of dist

## Goal

This story remediates [I-0035](../../../design/issues/I-0035-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md), "The TypeScript client's npm package ships its compiled tests and test fixtures, because package.json publishes all of dist". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0035 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0035 is closed with `flai issue close I-0035 --reason` saying what fixed it

## Tasks
- T-0180 Leave the compiled tests and the test fixture out of the npm package, with a test of what npm would pack
- T-0181 Close I-0035 with what fixed it

## Notes

### Planning

Proposed solution, from the one instance of I-0035: exclude `dist/**/*.test.*` and `dist/fake-workload-api.*` with negated entries in `files` in `client-typescript/package.json`, and hold it with a test that reads what `npm pack --dry-run` would publish. The tests still build into `dist`, where `npm test` runs them. The other way, a second `tsconfig` that builds the tests elsewhere, changes more files for the same package.

No `after`: the story reads nothing another open story writes. S-0044, which added the fixture, is done.

| Touch | From |
|-------|------|
| `client-typescript/package.json` | design: I-0035 names its `files` entry |
| `client-typescript/src/package.test.ts` | layout: a new test beside the others, which `npm test` runs |
| `design/system/release.md` | design: its table "What a publish depends on" holds each rule a package check keeps |
| `design/issues/I-0035-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md` | design: criterion 2 closes it |
| `design/issues/summary.md` | layout: closing an issue rewrites it |

Left out of what `flai touches suggest` listed: `package-lock.json`, since no dependency changes; the release workflow, CI, and `scripts/`, since all of them already run `npm test`; `docs/operators/release.md` and the client README, since no operator or consumer step changes.

Forecast: 20m, under flai's 26m (median 216 s per unit of size over 4 done remediation stories, size 7). The fix and its test are small, and the other three files are short record edits. Delivery stays at flai's 2026-12-07T22:00:00Z.

Cost of delay: 12.50 USD a week, as `flai cod` gives it, unadjusted. It is 5m of time lost per cycle at 150 USD an hour. The orchestrator set that input on 2026-12-07 from the recommendation on TH-0066.
