---
id: T-0183
type: task
nature: improvement
title: make test and the CI check job run the tier test
status: done
parent: S-0048
owner: alex
created: 2026-12-07T21:31:16Z
updated: 2026-12-07T21:50:16Z
transitions:
  - to: ready
    at: 2026-12-07T21:49:33Z
    by: agent-S-0048
  - to: in-progress
    at: 2026-12-07T21:49:33Z
    by: agent-S-0048
  - to: done
    at: 2026-12-07T21:50:16Z
    by: agent-S-0048
stream: S-0048
tags: [ci, scripts]
touches: [scripts/test.sh, ".github/workflows/system-flow-check.yml"]
after: [T-0182]
usage:
  source: log
  seconds: 43
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 18
      output: 6431
      cache_read: 1175536
      cache_write: 37957
      cost: 0.3082
---
# T-0183 make test and the CI check job run the tier test

## Work

Waits for T-0182, which writes `scripts/test-tiers.sh` and the tiers it checks.

Run `scripts/test-tiers.sh` from `scripts/test.sh`, which people and `make test` keep using as the whole suite. Run it in the `check` job of `system-flow-check.yml` after the step that installs `flai`, with `if: ${{ !cancelled() }}` as the other steps have, so that a script or a component added without a tier fails on `main`.

## Done when

- `scripts/test.sh` runs `scripts/test-tiers.sh` and names it among the failures when it fails.
- The `check` job runs it after `flai` is installed.

## Notes
