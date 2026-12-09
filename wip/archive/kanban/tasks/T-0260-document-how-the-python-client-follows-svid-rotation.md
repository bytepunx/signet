---
id: T-0260
type: task
nature: remediation
title: Document how the Python client follows SVID rotation
status: done
parent: S-0071
owner: alex
created: 2026-12-09T00:40:59Z
updated: 2026-12-09T01:41:13Z
transitions:
  - to: ready
    at: 2026-12-09T01:38:50Z
    by: agent-S-0071
  - to: in-progress
    at: 2026-12-09T01:38:50Z
    by: agent-S-0071
  - to: done
    at: 2026-12-09T01:41:13Z
    by: agent-S-0071
stream: S-0071
tags: [client-python]
touches: [client-python/README.md, docs/users/index.md]
after: [T-0258]
usage:
  source: log
  seconds: 143
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 3180
      cache_read: 392820
      cache_write: 12375
      cost: 0.1145
---
# T-0260 Document how the Python client follows SVID rotation

## Work

Waits for T-0258, whose behaviour these pages describe.

- `client-python/README.md`: say under Workload access what a rotation and an expiry do to calls, watches, and a held restart lock, and add the new tests to the test list. Leave the SPIFFE support status, that `dial_workload` cannot connect where signet's certificate has no DNS name, as true as it is. Do not edit `CHANGELOG.md`, which is no longer maintained.
- `docs/users/index.md`: change the Python row of the table about what you do at expiry, and the paragraph below it that tells Python callers to replace the channel. Leave Elixir's, and leave I-0047's note about the server's certificate.

## Done when

- Neither page tells a Python caller to dial again before the SVID expires.
- Both say that a stream or restart lock still ends at the expiry.
- `scripts/lint-md.sh` and `flai check --strict` pass.

## Notes
