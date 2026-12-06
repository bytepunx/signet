---
id: T-0111
type: task
nature: remediation
title: Run the head check from scripts/fetch.sh, the publish formula's first step
status: done
parent: S-0033
owner: alex
created: 2026-11-29T13:35:27Z
updated: 2026-12-06T08:47:00Z
transitions:
  - to: ready
    at: 2026-12-06T08:46:55Z
    by: agent-S-0033
  - to: in-progress
    at: 2026-12-06T08:46:55Z
    by: agent-S-0033
  - to: done
    at: 2026-12-06T08:47:00Z
    by: agent-S-0033
stream: S-0033
tags: [release, scripts]
touches: [scripts/fetch.sh, scripts/test-check-release-head.sh]
after: [T-0110]
usage:
  source: log
  seconds: 5
  estimated: true
  priced_by: harness
  models: []
---
# T-0111 Run the head check from scripts/fetch.sh, the publish formula's first step

## Work

Waits for T-0110, whose script it calls and whose test it extends.

- After `git fetch --tags`, `scripts/fetch.sh` runs `scripts/check-release-head.sh` and exits as it does, so the publish formula stops at its first step. Update the script's header comment.
- Extend `scripts/test-check-release-head.sh`: `scripts/fetch.sh` in the throwaway repository exits non-zero on the I-0011 shape and zero on a good `main`. `scripts/fetch.sh` came from the template, so this case is what catches a `flai upgrade` that drops the call.

## Done when

- [ ] `scripts/fetch.sh` refuses a checkout the head check refuses, after it has fetched
- [ ] The test fails when the call is removed from `scripts/fetch.sh`

## Notes
