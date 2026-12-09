---
id: T-0276
type: task
nature: improvement
title: Rewrite the Python SPIFFE documentation for a client that connects
status: done
parent: S-0075
owner: alex
created: 2026-12-09T04:26:18Z
updated: 2026-12-09T04:56:38Z
transitions:
  - to: ready
    at: 2026-12-09T04:54:50Z
    by: agent-S-0075
  - to: in-progress
    at: 2026-12-09T04:54:50Z
    by: agent-S-0075
  - to: done
    at: 2026-12-09T04:56:38Z
    by: agent-S-0075
stream: S-0075
tags: [client-python, docs]
touches: [client-python/README.md, design/system/overview.md]
after: [T-0275]
usage:
  source: log
  seconds: 108
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 5697
      cache_read: 1032952
      cache_write: 18498
      cost: 0.2343
---
# T-0276 Rewrite the Python SPIFFE documentation for a client that connects

## Work

Change the documents that say `dial_workload` does not work, after the code does (T-0275), so they describe what shipped.

- `client-python/README.md`, "SPIFFE support": remove the status line "dial_workload does not work against a real signet server", the account of the hostname check as a hard upstream limit, and the pointer to issue 14 of the retired clients repository. Say what the client does now: it verifies the server's SPIFFE ID is a member of the trust domain, as the Go client does, through a bridge on a private unix socket in the process, and it needs no DNS name on signet's certificate. State what the bridge costs: one extra copy of each byte inside the process, a socket in a temporary directory with mode 0700, and a thread per open connection. Keep the paragraph on the `spiffe` package.
- Link the new ADR from T-0273 where the README describes the connection rules next to ADR-0007, and say in one line that the ADR-0007 text still holds.
- `design/system/overview.md`: add the one line that a Python channel's TLS runs in a bridge so that a certificate with only a SPIFFE URI is accepted, with a link to the ADR.
- `docs/users/index.md`: remove any statement that the Python workload client cannot connect, if one is there; keep the table's rows as they are.

## Done when

- No document under `client-python/`, `docs/`, or `design/system/` says the Python workload client cannot connect to signet or points to issue 14 of the retired repository for it.
- Every link in the changed files resolves and `flai check --strict` and the markdown lint pass.

## Notes
