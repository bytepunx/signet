---
id: T-0220
type: task
nature: remediation
title: Document that a workload connection ends when the client certificate expires, and what a client must do
status: done
parent: S-0063
owner: alex
created: 2026-12-07T23:56:52Z
updated: 2026-12-08T03:27:18Z
transitions:
  - to: ready
    at: 2026-12-08T03:24:08Z
    by: agent-S-0063
  - to: in-progress
    at: 2026-12-08T03:24:08Z
    by: agent-S-0063
  - to: done
    at: 2026-12-08T03:27:18Z
    by: agent-S-0063
stream: S-0063
tags: [server]
touches: [docs/users/index.md, server/docs/restart-lock.md, server/docs/configuration.md, docs/users/elixir-client.md]
after: [T-0218, T-0219]
usage:
  source: log
  seconds: 190
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 20
      output: 10322
      cache_read: 1658032
      cache_write: 52046
      cost: 0.4394
---
# T-0220 Document that a workload connection ends when the client certificate expires, and what a client must do

## Work

Say in the users' guide that signet closes a workload connection when the client certificate on it expires, that a client must rotate its SVID and connect again, and which clients do not yet, with their issues. In `server/docs/restart-lock.md`, say that a lock held across the expiry is released and the holder takes it again. In `server/docs/configuration.md`, say under watching for changes that a watch stream ends then and is opened again.

It waits for T-0218, whose ADR settles the behaviour to describe, and for T-0219, which says which clients do not cope.

## Done when

- The three documents say what happens at expiry and what the caller does, and link the ADR.
- `updated` is bumped in each document that has front matter, and the markdown lint passes.

## Notes
