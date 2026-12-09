---
id: T-0257
type: task
nature: remediation
title: Close I-0047 with what fixed it
status: done
parent: S-0073
owner: alex
created: 2026-12-09T00:40:52Z
updated: 2026-12-09T09:36:39Z
transitions:
  - to: ready
    at: 2026-12-09T09:36:33Z
    by: agent-S-0073
  - to: in-progress
    at: 2026-12-09T09:36:33Z
    by: agent-S-0073
  - to: done
    at: 2026-12-09T09:36:39Z
    by: agent-S-0073
stream: S-0073
tags: [client-go, client-python, client-rust, client-csharp, client-elixir]
touches: [design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md, design/issues/summary.md]
after: [T-0254]
usage:
  source: log
  seconds: 6
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 2537
      cache_read: 254271
      cache_write: 11065
      cost: 0.0853
---
# T-0257 Close I-0047 with what fixed it

## Work

- Waits for T-0254, so that the issue is closed only once the five clients and their documents are done.
- Close it with `flai issue close I-0047 --reason`, naming the ADR and each client's test.

## Done when

- I-0047 is closed with a reason that says what fixed it.
- `design/issues/summary.md` agrees.

## Notes
