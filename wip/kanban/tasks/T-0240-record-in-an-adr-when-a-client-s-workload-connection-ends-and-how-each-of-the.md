---
id: T-0240
type: task
nature: remediation
title: Record in an ADR when a client's workload connection ends, and how each of the five clients enforces it
status: done
parent: S-0073
owner: alex
created: 2026-12-09T00:40:29Z
updated: 2026-12-09T04:42:22Z
transitions:
  - to: ready
    at: 2026-12-09T04:27:39Z
    by: agent-S-0073
  - to: in-progress
    at: 2026-12-09T04:27:40Z
    by: agent-S-0073
  - to: done
    at: 2026-12-09T04:42:22Z
    by: agent-S-0073
stream: S-0073
tags: [client-go, client-python, client-rust, client-csharp, client-elixir]
touches: [design/adrs/README.md, design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md]
usage:
  source: log
  seconds: 882
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 142
      output: 76629
      cache_read: 6305799
      cache_write: 264036
      cost: 2.1618
---
# T-0240 Record in an ADR when a client's workload connection ends, and how each of the five clients enforces it

## Work

- Read ADR-0003, ADR-0004, the ADRs S-0071 and S-0072 added for Python and Elixir, `server/internal/server/expiry.go`, and the answers on the plan's thread on S-0073.
- Write an ADR with `flai adr new`. It applies ADR-0003's rule to the Go, Python, Rust, C#, and Elixir clients: a workload connection carries nothing once either end's verified chain has expired, and no handshake is made with an expired SVID. Say what ADR-0003 and ADR-0004 leave open for them: the margin before the expiry, the error a call fails with, and that admin connections do not change.
- Name each client's mechanism. First find out, from the library's own source or a short probe, whether it gives the client the server's certificate on one connection and a way to end that connection alone. grpcio is the doubtful one.
- Where a library gives neither, take the route chosen on the plan's thread, or ask on a new thread before that client's task starts.

## Done when

- The ADR is accepted and listed in `design/adrs/README.md`.
- It names a mechanism for each of the five clients that was checked against the library, not assumed.

## Notes
