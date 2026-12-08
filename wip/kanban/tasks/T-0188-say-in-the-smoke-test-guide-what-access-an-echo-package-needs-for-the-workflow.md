---
id: T-0188
type: task
nature: remediation
title: Say in the smoke-test guide what access an echo package needs for the workflow to push it
status: done
parent: S-0051
owner: alex
created: 2026-12-07T23:54:42Z
updated: 2026-12-08T01:19:27Z
transitions:
  - to: ready
    at: 2026-12-08T01:19:17Z
    by: agent-S-0051
  - to: in-progress
    at: 2026-12-08T01:19:18Z
    by: agent-S-0051
  - to: done
    at: 2026-12-08T01:19:27Z
    by: agent-S-0051
stream: S-0051
tags: [ci]
touches: [docs/operators/smoke-tests.md]
usage:
  source: log
  seconds: 9
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 723
      cache_read: 220145
      cache_write: 11760
      cost: 0.0763
---
# T-0188 Say in the smoke-test guide what access an echo package needs for the workflow to push it

## Work

`## What you must set` in `docs/operators/smoke-tests.md` covers pull access only. Add the push access that I-0013 was about:

- A package that this repository's workflow creates gives the workflow write access.
- A package created elsewhere refuses the push with `denied: permission_denied: write_package`. The five were created by `bytepunx/signet-clients`.
- The fix is in the package's settings on ghcr.io: under Manage Actions access, add `bytepunx/signet` with the Write role. Do it once per package, then run the failed jobs again. I-0013 records that no REST endpoint sets it.

Bump the file's `updated` date.

## Done when

- The guide names the error, the setting, the role, and what to run again.
- `flai test docs/operators/smoke-tests.md` passes.

## Notes
