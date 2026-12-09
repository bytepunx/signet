---
id: T-0258
type: task
nature: remediation
title: Dial Python workload channels through the rotating channel, with a test that holds one across the SVID's expiry
status: done
parent: S-0071
owner: alex
created: 2026-12-09T00:40:54Z
updated: 2026-12-09T01:38:36Z
transitions:
  - to: ready
    at: 2026-12-09T01:21:34Z
    by: agent-S-0071
  - to: in-progress
    at: 2026-12-09T01:21:34Z
    by: agent-S-0071
  - to: done
    at: 2026-12-09T01:38:36Z
    by: agent-S-0071
stream: S-0071
tags: [client-python]
touches: [client-python/src/signet_client/workload.py, client-python/tests/test_workload.py, client-python/tests/test_workload_expiry.py]
after: [T-0253]
usage:
  source: log
  seconds: 1022
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 39
      output: 23437
      cache_read: 2894978
      cache_write: 91201
      cost: 0.8435
---
# T-0258 Dial Python workload channels through the rotating channel, with a test that holds one across the SVID's expiry

## Work

Waits for T-0253, whose channel this one makes `dial_workload` return.

Return that channel from `dial_workload`, in place of the one built from static `grpc.ssl_channel_credentials`. Keep the `(channel, source)` pair and its errors, so that no caller changes. Correct the docstring.

Reproduce I-0045 in `client-python/tests/test_workload_expiry.py`, with real handshakes: a local gRPC server that requires a client certificate, short-lived certificates, a fake source that rotates, and a server that drops the connection at the client certificate's expiry, as ADR-0004 says. Give the server certificate a DNS name: grpc-python refuses one with only a SPIFFE URI, as the client's README says under SPIFFE support. Show that the test fails against `main`'s `workload.py`.

## Done when

- A stub made before a rotation still answers after the first SVID has expired.
- A bundle watch from `watch_bundle` receives a change after the first SVID has expired.
- The server sees no handshake with an expired certificate.
- The new test fails against `main`'s `workload.py` and passes here, and `scripts/test-client-python.sh` passes.

## Notes
