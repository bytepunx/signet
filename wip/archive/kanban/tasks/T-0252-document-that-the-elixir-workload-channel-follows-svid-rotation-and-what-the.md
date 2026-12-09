---
id: T-0252
type: task
nature: remediation
title: Document that the Elixir workload channel follows SVID rotation, and what the caller still does
status: done
parent: S-0072
owner: alex
created: 2026-12-09T00:40:49Z
updated: 2026-12-09T01:52:50Z
transitions:
  - to: ready
    at: 2026-12-09T01:50:14Z
    by: agent-S-0072
  - to: in-progress
    at: 2026-12-09T01:50:14Z
    by: agent-S-0072
  - to: done
    at: 2026-12-09T01:52:50Z
    by: agent-S-0072
stream: S-0072
tags: [client-elixir]
touches: [client-elixir/README.md, docs/users/elixir-client.md, docs/users/index.md]
after: [T-0249]
usage:
  source: log
  seconds: 156
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 16
      output: 11071
      cache_read: 1430680
      cache_write: 72741
      cost: 0.4915
---
# T-0252 Document that the Elixir workload channel follows SVID rotation, and what the caller still does

## Work

Three places tell the Elixir user to connect again before the SVID expires.

- `docs/users/index.md`, "When your SVID expires": the Elixir row of the table and the paragraph about Python and Elixir. Change only what is Elixir's: S-0071 changes Python's, and may have done so first.
- `docs/users/elixir-client.md`: the sentence that says the channel does not take a new SVID.
- `client-elixir/README.md`: what the source and the channel do on rotation.

Say what the caller still does: take a restart lock again after `lock_lost`, repeat a call that failed at the expiry only after checking whether it was carried out, and expect a watch to miss a change made while it was closed (I-0048). Keep the sentence about the server's certificate (I-0047) as it is.

This task waits for T-0249, whose behaviour it describes.

## Done when

- No document says an Elixir caller must connect again to get a new SVID.
- The three documents say the same thing, with one of them the source and the others linking to it where they can.
- The markdown lint passes.

## Notes
