---
id: T-0254
type: task
nature: remediation
title: Document that every client ends a connection when the server's certificate expires
status: backlog
parent: S-0073
owner: alex
created: 2026-12-09T00:40:50Z
updated: 2026-12-09T00:40:50Z
transitions: []
stream: S-0073
tags: [client-go, client-python, client-rust, client-csharp, client-elixir]
touches: [docs/users/index.md, docs/users/elixir-client.md, design/system/overview.md]
after: [T-0242, T-0243, T-0245, T-0247, T-0250]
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
