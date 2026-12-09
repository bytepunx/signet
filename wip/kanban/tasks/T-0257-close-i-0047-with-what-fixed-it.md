---
id: T-0257
type: task
nature: remediation
title: Close I-0047 with what fixed it
status: backlog
parent: S-0073
owner: alex
created: 2026-12-09T00:40:52Z
updated: 2026-12-09T00:40:52Z
transitions: []
stream: S-0073
tags: [client-go, client-python, client-rust, client-csharp, client-elixir]
touches: [design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md, design/issues/summary.md]
after: [T-0254]
---
# T-0257 Close I-0047 with what fixed it

## Work

- Waits for T-0254, so that the issue is closed only once the five clients and their documents are done.
- Close it with `flai issue close I-0047 --reason`, naming the ADR and each client's test.

## Done when

- I-0047 is closed with a reason that says what fixed it.
- `design/issues/summary.md` agrees.

## Notes
