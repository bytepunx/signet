---
id: T-0113
type: task
nature: improvement
title: Document the head check in the publish runbook, release design, and conventions
status: done
parent: S-0033
owner: alex
created: 2026-11-29T13:35:34Z
updated: 2026-12-06T08:51:15Z
transitions:
  - to: ready
    at: 2026-12-06T08:46:55Z
    by: agent-S-0033
  - to: in-progress
    at: 2026-12-06T08:46:55Z
    by: agent-S-0033
  - to: done
    at: 2026-12-06T08:51:15Z
    by: agent-S-0033
stream: S-0033
tags: [release, docs]
touches: [docs/operators/release.md, design/system/release.md, design/conventions/git.md, design/workflows/formulas/publish.md, scripts/README.md]
after: [T-0110]
usage:
  source: log
  seconds: 260
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 1203
      cache_read: 438006
      cache_write: 7974
      cost: 0.0877
---
# T-0113 Document the head check in the publish runbook, release design, and conventions

## Work

Waits for T-0110, whose script it describes. It shares no file with T-0111, so the two can run together.

- `docs/operators/release.md`, under Publish: the commands become `scripts/fetch.sh && flai release --pending --dry-run && flai release --pending`. Say what the check refuses and what to do on each refusal. Say that a bare `flai release --pending`, and the board's Publish action, run no such check.
- `design/system/release.md`, under Flow: the publish step tags only after the head check, and why (I-0011).
- `design/conventions/git.md`, below the marker only: in this project, publishing starts with `scripts/fetch.sh` in place of `git fetch`.
- `design/workflows/formulas/publish.md`, below the marker only: the first step also refuses a checkout the head check refuses.
- `scripts/README.md`: rows for `check-release-head.sh` and its test, and `fetch.sh`'s row now says it checks the head.
- Bump `updated` in each file that has it.

## Done when

- [ ] An operator following the runbook runs the check before any tag is written
- [ ] The runbook says which ways of publishing are not checked
- [ ] No line above a marker is changed, and the markdown lint passes

## Notes
