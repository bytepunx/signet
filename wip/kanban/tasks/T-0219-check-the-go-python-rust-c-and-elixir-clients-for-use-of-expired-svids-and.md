---
id: T-0219
type: task
nature: research
title: "Check the Go, Python, Rust, C#, and Elixir clients for use of expired SVIDs, and record what each does"
status: done
parent: S-0063
owner: alex
created: 2026-12-07T23:56:48Z
updated: 2026-12-08T03:24:06Z
transitions:
  - to: ready
    at: 2026-12-08T03:13:11Z
    by: agent-S-0063
  - to: in-progress
    at: 2026-12-08T03:13:12Z
    by: agent-S-0063
  - to: done
    at: 2026-12-08T03:24:06Z
    by: agent-S-0063
stream: S-0063
tags: [client-go, client-python, client-rust, client-csharp, client-elixir]
touches: [design/issues/summary.md]
usage:
  source: log
  seconds: 654
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 43
      output: 21429
      cache_read: 3442080
      cache_write: 108047
      cost: 0.9122
---
# T-0219 Check the Go, Python, Rust, C#, and Elixir clients for use of expired SVIDs, and record what each does

## Work

I-0038 says that checking the other clients for the same behaviour belongs with the fix. For each of the five, find out from its code, and its dependency's where the code does not settle it:

- whether a new handshake presents the current SVID or the one read at dial;
- whether it goes on using an SVID that has expired, for instance while the Workload API is unreachable;
- whether anything closes its connection when either certificate expires;
- what it does when the server closes the connection: whether a watch opens again, and how a held restart lock reports the loss.

Read at planning time, to be confirmed: none of the five closes a connection at expiry; Go, Rust, and C# rotate; Python (`workload.py`) and Elixir (`workload.ex`) fix the certificate at dial, so once the server enforces the expiry a channel kept past it stops working until it is dialed again. Elixir's `x509_source.ex` also keeps the last identity current when the stream fails.

Record each gap with `flai issue new`, or bump an issue that already holds it, naming the client and the files. Fix no client in this story: each fix is a story of its own.

This task waits for no other: it changes no code.

## Done when

- Each of the five clients has an answer to the four questions, recorded in an issue, or in the story's Notes where there is no gap.
- Every gap found is an open issue under `design/issues/`.

## Notes
