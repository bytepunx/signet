---
id: T-0223
type: task
nature: improvement
title: Run the convention merge test in the suite, its own tier, and the check job
status: done
parent: S-0064
owner: alex
created: 2026-12-08T03:48:49Z
updated: 2026-12-08T03:54:25Z
transitions:
  - to: ready
    at: 2026-12-08T03:53:41Z
    by: agent-S-0064
  - to: in-progress
    at: 2026-12-08T03:53:41Z
    by: agent-S-0064
  - to: done
    at: 2026-12-08T03:54:25Z
    by: agent-S-0064
stream: S-0064
tags: [testing, ci]
touches: [system-flow.yaml, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml"]
after: [T-0222]
usage:
  source: log
  seconds: 44
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 21
      output: 8138
      cache_read: 1010879
      cache_write: 49385
      cost: 0.3628
---
# T-0223 Run the convention merge test in the suite, its own tier, and the check job

## Work

Add a tier for `scripts/test-convention-merge.sh` with `flai manifest set tests=<JSON>`, which replaces the whole list. Its paths are the script, `.gitattributes`, and `design/conventions/*.md`. Run the script from `scripts/test.sh` and from the `check` job of `.github/workflows/system-flow-check.yml`, and add its row to `scripts/README.md`.

It waits for T-0222, which writes the script: `scripts/test-tiers.sh` fails on a script that `test.sh` runs and no tier names.

## Done when

- `flai test .gitattributes` runs the new tier and passes.
- `scripts/test-tiers.sh` passes.
- `scripts/test.sh` and the `check` job run the script, and `scripts/README.md` lists it.

## Notes
