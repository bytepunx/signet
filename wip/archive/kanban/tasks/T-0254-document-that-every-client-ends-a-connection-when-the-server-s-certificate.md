---
id: T-0254
type: task
nature: remediation
title: Document that every client ends a connection when the server's certificate expires
status: done
parent: S-0073
owner: alex
created: 2026-12-09T00:40:50Z
updated: 2026-12-09T09:36:30Z
transitions:
  - to: ready
    at: 2026-12-09T09:36:10Z
    by: agent-S-0073
  - to: in-progress
    at: 2026-12-09T09:36:10Z
    by: agent-S-0073
  - to: done
    at: 2026-12-09T09:36:30Z
    by: agent-S-0073
stream: S-0073
tags: [client-go, client-python, client-rust, client-csharp, client-elixir]
touches: [docs/users/index.md, docs/users/elixir-client.md, design/system/overview.md]
after: [T-0242, T-0243, T-0245, T-0247, T-0250]
usage:
  source: log
  seconds: 20
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 19
      output: 9986
      cache_read: 1000751
      cache_write: 43548
      cost: 0.3359
---
# T-0254 Document that every client ends a connection when the server's certificate expires

## Work

- Waits for the five client tasks, so that it describes what they built.
- In `docs/users/index.md`, under "When your SVID expires", say that a client ends a connection when either end's certificate expires and what the caller does then. Remove the sentence that names I-0047 as open.
- Bring `docs/users/elixir-client.md` and the Parts of `design/system/overview.md` in line.

## Done when

- No document says that a client keeps a connection past the server certificate's expiry.
- `flai check --strict` reports nothing on the three files.

## Notes
