---
id: S-0071
type: story
nature: remediation
title: The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry
status: done
owner: alex
created: 2026-12-09T00:36:52Z
updated: 2026-12-09T04:24:12Z
transitions:
  - to: ready
    at: 2026-12-09T01:10:48Z
    by: alex
  - to: in-progress
    at: 2026-12-09T01:10:54Z
    by: agent-S-0071
  - to: review
    at: 2026-12-09T01:43:26Z
    by: agent-S-0071
  - to: done
    at: 2026-12-09T04:24:12Z
    by: alex
tags: [client-python]
topics: [spiffe, security]
touches: [client-python/src/signet_client/_rotation.py, client-python/src/signet_client/workload.py, client-python/tests/test_rotation.py, client-python/tests/test_workload.py, client-python/tests/test_workload_expiry.py, client-python/README.md, docs/users/index.md, design/adrs/README.md, design/issues/I-0045-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md, design/issues/summary.md, design/issues/I-0051-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md, design/adrs/0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md, design/system/overview.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1958
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 1
      work: 33
  models:
    - model: claude-sonnet-5-5
      input: 130
      output: 78046
      cache_read: 9640341
      cache_write: 303702
      cost: 2.809
  strategic:
    - kind: planner
      seconds: 210
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 131
          output: 8537
          cache_read: 11038955
          cache_write: 66033
          cost: 2.0106
    - kind: orchestrator
      seconds: 86
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 24
          output: 245
          cache_read: 665002
          cache_write: 147251
          cost: 0.5253
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: orchestrator
    at: 2026-12-09T00:42:53Z
  value: 25
  by: planner-S-0071
  at: 2026-12-09T00:43:07Z
forecast:
  duration: 35m
  delivery: 2026-12-09T02:12:00Z
  basis: "Its own forecast of 35m; 4th in the pull order with an in-progress limit of 4, behind S-0068, S-0069 and S-0070."
  by: flai
  at: 2026-12-09T01:10:31Z
finalized:
  by: alex
  at: 2026-12-09T01:10:46Z
---
# S-0071 The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry

## Goal

This story remediates [I-0045](../../../design/issues/I-0045-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md), "The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0045 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0045 is closed with `flai issue close I-0045 --reason` saying what fixed it

## Tasks
- T-0253 Add a Python channel that opens a connection per SVID and makes no call on an expired one
- T-0258 Dial Python workload channels through the rotating channel, with a test that holds one across the SVID's expiry
- T-0260 Document how the Python client follows SVID rotation
- T-0261 Close I-0045 with what fixed it

## Notes

### Planning

Proposed solution: `dial_workload` returns a channel that opens a new connection for each SVID and makes no call on an expired one, as ADR-0003 does for TypeScript. The server certificate's expiry stays with I-0047.

A limit on what this is worth: the client's README says `dial_workload` cannot connect to a signet server whose certificate has no DNS or IP name. This story does not change that, and its test uses a server certificate with a DNS name.

Touches, none declared before. No folder touch is kept. The ADR's own file is added by `flai adr new --commit`.

| Touch | From |
|-------|------|
| `client-python/src/signet_client/workload.py` | the issue's instance |
| `client-python/src/signet_client/_rotation.py` | layout: a new module for the channel |
| `client-python/tests/test_rotation.py`, `test_workload_expiry.py` | layout: new tests |
| `client-python/tests/test_workload.py` | layout |
| `client-python/README.md` | co-change and the code layout |
| `docs/users/index.md` | design: it names I-0045 and tells Python callers to dial again |
| `design/adrs/README.md` | design: a decision modelled on ADR-0003 |
| `design/issues/I-0045-…md`, `design/issues/summary.md` | criterion 2 |

Left out, though `flai touches suggest` lists them by co-change: `admin.py`, `tests/fakes.py`, `tests/test_grpc_adapters.py`, and `tests/test_lock.py`. `restart.py` is left out too: its watch already reopens on the same stub.

Forecast: 35m. `flai forecast` gave 22m from size 12. Raised for the channel wrapper and the real-TLS test. S-0063, a smaller fix of the same kind, took 23m. Delivery is flai's 01:23Z plus the 13m added.

Cost of delay: 25 USD a week, as `flai cod` gives it, unadjusted. It is 10m of time lost a week at 150 USD an hour. The orchestrator set that input, as recommended on TH-0091.

`after`: none. The story reads no other open story's output.
