---
id: T-0184
type: task
nature: improvement
title: The contributors guide and the scripts README say which tests a change runs
status: done
parent: S-0048
owner: alex
created: 2026-12-07T21:31:19Z
updated: 2026-12-07T21:54:19Z
transitions:
  - to: ready
    at: 2026-12-07T21:50:21Z
    by: agent-S-0048
  - to: in-progress
    at: 2026-12-07T21:50:22Z
    by: agent-S-0048
  - to: done
    at: 2026-12-07T21:54:18Z
    by: agent-S-0048
stream: S-0048
tags: [docs]
touches: [docs/contributors/index.md, scripts/README.md, design/tech/markdownlint.md, design/system/release.md]
after: [T-0182]
usage:
  source: log
  seconds: 236
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 22
      output: 8060
      cache_read: 1473194
      cache_write: 47568
      cost: 0.3863
---
# T-0184 The contributors guide and the scripts README say which tests a change runs

## Work

Waits for T-0182, whose tiers these documents describe.

In `docs/contributors/index.md`, say that `flai test` and a story's close-out run only the tiers the changed paths select, that `make test` still runs the whole suite, and that a new test script or component needs a tier, added with `flai manifest set tests=<JSON>`. In `scripts/README.md`, add `test-tiers.sh` and correct the rows that say only `test.sh` runs a script. In `design/tech/markdownlint.md`, add the `markdown` tier to what runs the lint.

S-0046 plans changes to the same three files. Keep to the lines about test selection.

## Done when

- The three documents say what runs, and none says `flai test` runs the whole suite.
- `scripts/lint-md.sh` passes.

## Notes
