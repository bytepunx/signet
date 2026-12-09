---
id: T-0232
type: task
nature: feature
title: Document what the kluster checks run and how to run them by hand
status: done
parent: S-0066
owner: alex
created: 2026-12-09T00:12:16Z
updated: 2026-12-09T00:16:27Z
transitions:
  - to: ready
    at: 2026-12-09T00:15:59Z
    by: agent-S-0066
  - to: in-progress
    at: 2026-12-09T00:15:59Z
    by: agent-S-0066
  - to: done
    at: 2026-12-09T00:16:27Z
    by: agent-S-0066
stream: S-0066
tags: []
touches: [docs/operators/kluster.md, scripts/README.md, docs/operators/index.md]
after: [T-0230]
usage:
  source: log
  seconds: 28
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 7
      output: 2809
      cache_read: 661845
      cache_write: 11789
      cost: 0.1399
---
# T-0232 Document what the kluster checks run and how to run them by hand

## Work

Say in `docs/operators/kluster.md` what the checks run, the variables they read, when flai runs them, and how to run them by hand. Add the two scripts to `scripts/README.md`.

Waits for T-0230: it describes what that script does.

## Done when

- A reader can run the checks by hand against a story's namespace and the default one from the page alone.
- `scripts/lint-md.sh` passes.

## Notes
