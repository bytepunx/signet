---
id: T-0298
type: task
nature: remediation
title: Close I-0058 with what fixed it
status: done
parent: S-0080
owner: alex
created: 2026-12-09T06:13:59Z
updated: 2026-12-09T09:34:27Z
transitions:
  - to: ready
    at: 2026-12-09T09:34:25Z
    by: agent-S-0080
  - to: in-progress
    at: 2026-12-09T09:34:25Z
    by: agent-S-0080
  - to: done
    at: 2026-12-09T09:34:27Z
    by: agent-S-0080
stream: S-0080
tags: [client-elixir]
touches: [design/issues/I-0058-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md, design/issues/summary.md]
after: [T-0297]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models: []
---
# T-0298 Close I-0058 with what fixed it

## Work

Waits for T-0297, whose change and stress runs the reason names.

Run `flai issue close I-0058 --reason "<reason>"`, the reason saying that the connection test's short SVIDs lived 6 s, 5 s of them usable before the client's connection closes, and that T-0297 gave them 12 s and widened the waits to 25 s; the file passed alone and under load. Keep `design/issues/summary.md` as the command leaves it.

## Done when

- I-0058 is closed with that reason.
- `flai check --strict` is clean.

## Notes
