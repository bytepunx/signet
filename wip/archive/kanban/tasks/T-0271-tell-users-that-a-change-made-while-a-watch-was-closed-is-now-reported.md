---
id: T-0271
type: task
nature: remediation
title: Tell users that a change made while a watch was closed is now reported
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:43:24Z
updated: 2026-12-09T01:26:46Z
transitions:
  - to: ready
    at: 2026-12-09T01:22:50Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:22:50Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:26:46Z
    by: agent-S-0074
stream: S-0074
tags: [server]
touches: [docs/users/index.md, server/docs/configuration.md, client-typescript/README.md]
after: [T-0264, T-0265, T-0266, T-0267, T-0268, T-0269, T-0270]
usage:
  source: log
  seconds: 236
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 2841
      cache_read: 814561
      cache_write: 13383
      cost: 0.1569
---
# T-0271 Tell users that a change made while a watch was closed is now reported

## Work

Rewrite "Changes made while a watch is closed" in `docs/users/index.md`, and "Watching for any change" in `server/docs/configuration.md`. Say what the opening event and the revision are, and what a caller of the raw stream does with them. Update the Go example there.

Say what stays open:

- A change between a service's first fetch and the first open of its watch is not reported.
- Python and Elixir callers who start a new watch on a new connection have nothing to compare (I-0045, I-0046).
- A client or server older than this change behaves as before.

Waits for the server task and the six client tasks, since it describes what they built.

## Done when

- Neither document says that a change made while a watch was closed is lost, except in the cases above.
- The markdown tier of `flai test` passes on both files.

## Notes
