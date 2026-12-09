---
id: S-0075
type: story
nature: remediation
title: Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI
status: done
owner: alex
created: 2026-12-09T04:24:13Z
updated: 2026-12-09T05:13:52Z
transitions:
  - to: ready
    at: 2026-12-09T04:40:07Z
    by: alex
  - to: in-progress
    at: 2026-12-09T04:40:10Z
    by: agent-S-0075
  - to: review
    at: 2026-12-09T04:58:28Z
    by: agent-S-0075
  - to: done
    at: 2026-12-09T05:13:52Z
    by: alex
tags: [client-python]
topics: [client-python, python, spiffe, security]
touches: [client-python/src/signet_client/_tls_bridge.py, client-python/src/signet_client/_rotation.py, client-python/src/signet_client/workload.py, client-python/tests/uri_only_server.py, client-python/tests/test_uri_only_server.py, client-python/tests/test_tls_bridge.py, client-python/tests/test_workload_spiffe_server.py, client-python/tests/test_workload_expiry.py, client-python/README.md, design/adrs/README.md, design/system/overview.md, design/issues/I-0051-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md, design/issues/summary.md, design/adrs/0010-the-python-workload-client-makes-its-tls-connection-to-signet-in-a-bridge-that.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1106
  priced_by: harness
  empty_wakes: 1
  turns:
    - day: 2026-12-09
      ceremony: 1
      empty_wakes: 1
      work: 70
  models:
    - model: claude-sonnet-5-5
      input: 146
      output: 65420
      cache_read: 11861296
      cache_write: 212406
      cost: 2.6902
  strategic:
    - kind: planner
      seconds: 161
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 38
          output: 22833
          cache_read: 1531348
          cache_write: 118462
          cost: 0.8554
    - kind: orchestrator
      seconds: 47
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 33
          output: 183
          cache_read: 772313
          cache_write: 205133
          cost: 0.6402
forecast:
  duration: 4h
  delivery: 2026-12-10T01:15:00Z
  basis: "Its own forecast of 4h; 3rd in the pull order with an in-progress limit of 4, behind S-0073, S-0068 and S-0070."
  by: flai
  at: 2026-12-09T04:40:01Z
finalized:
  by: alex
  at: 2026-12-09T04:40:06Z
---
# S-0075 Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI

## Goal

This story remediates [I-0051](../../../design/issues/I-0051-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md), "Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0051 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0051 is closed with `flai issue close I-0051 --reason` saying what fixed it

## Tasks
- T-0273 Reproduce the SPIFFE-only server certificate failure with a real TLS server and record the chosen fix as an ADR
- T-0274 Add a TLS bridge that checks the server's SPIFFE ID in place of grpc-python's hostname check
- T-0275 Make each connection of the dialed channel go through the bridge, and prove dial_workload reaches a SPIFFE-only server
- T-0276 Rewrite the Python SPIFFE documentation for a client that connects
- T-0277 Close I-0051 with what fixed it

## Notes

### Planning

Proposed fix, since the issue names the cause and no fix: a per-connection TLS bridge in the Python client. Python's `ssl` makes the mTLS connection and checks the peer's single SPIFFE URI SAN against the trust domain, as `AuthorizeMemberOf` does in the Go, C#, and Elixir clients; grpc-python connects to the bridge over a private unix socket. grpc-python has no peer-verification hook (the issue says so; T-0273 re-checks it against the installed grpcio). The choice is open on TH-0097 for the operator; T-0273 records the decision in an ADR.

Touches, where each came from:

- Declared: none. `flai touches suggest S-0075` lists nothing without a path. From `client-python/src/signet_client/workload.py` it lists only `admin.py` and `tests/test_workload.py` at 67%, which this story does not change.
- Layout: `_rotation.py` holds `_open_channel`, the one place a channel's credentials are made. `workload.py` holds the docstrings that state the limit. `test_workload_expiry.py` and `test_rotation.py` give their server certificates a DNS name only to get past the hostname check.
- Design: ADR-0007 (one connection per SVID, which the bridge keeps), `client-python/README.md` § SPIFFE support, `design/system/overview.md`, and `docs/users/index.md` carry the statements the fix changes.
- New files, named by what the tasks add: `_tls_bridge.py`, `uri_only_server.py`, and three test files. The ADR is a new file in `design/adrs/` whose number is the next free one when T-0273 runs, so it is not named here. `design/adrs/README.md` is, and the close-out widens the touches to the ADR file.
- Issue files: `flai issue close` writes I-0051 and `design/issues/summary.md`.
- No folder touch is kept.

No `after`. S-0073 (server certificate expiry, I-0047) also edits `_rotation.py`, `workload.py`, `test_workload_expiry.py`, and `client-python/README.md`. This story reads no output of S-0073, and the trial merge judges the shared files. The question of building on S-0073's expiry watch is on TH-0097.

Forecast: `flai forecast` gives 2 minutes because the story had no touches and size 2, from stories that changed one or two files. This one adds a socket-level bridge and five new files over five tasks, so the forecast is 4h: about 45 minutes for the characterisation test and ADR, 1h30 for the bridge and its tests, 1h for wiring and the changed tests, 30 minutes for the documents, and 15 for closing the issue. The delivery is a guess behind S-0072, S-0073, S-0068, and S-0070 in the pull order.

Cost of delay: not set. `flai cod S-0075` refuses a story with no inputs, and the inputs are the operator's. They are asked for on TH-0097, with a recommendation.
