---
id: T-0275
type: task
nature: remediation
title: Make each connection of the dialed channel go through the bridge, and prove dial_workload reaches a SPIFFE-only server
status: done
parent: S-0075
owner: alex
created: 2026-12-09T04:26:07Z
updated: 2026-12-09T04:54:48Z
transitions:
  - to: ready
    at: 2026-12-09T04:52:12Z
    by: agent-S-0075
  - to: in-progress
    at: 2026-12-09T04:52:13Z
    by: agent-S-0075
  - to: done
    at: 2026-12-09T04:54:48Z
    by: agent-S-0075
stream: S-0075
tags: [client-python]
touches: [client-python/src/signet_client/_rotation.py, client-python/src/signet_client/workload.py, client-python/tests/test_workload_spiffe_server.py, client-python/tests/test_workload_expiry.py, client-python/src/signet_client/_tls_bridge.py, client-python/tests/uri_only_server.py]
after: [T-0274]
usage:
  source: log
  seconds: 155
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 14
      output: 6458
      cache_read: 1170916
      cache_write: 20968
      cost: 0.2656
---
# T-0275 Make each connection of the dialed channel go through the bridge, and prove dial_workload reaches a SPIFFE-only server

## Work

Wire the bridge in. It waits for T-0274, which adds `_tls_bridge.py`, because `_open_channel` calls it. T-0273's test server serves its tests.

- `client-python/src/signet_client/_rotation.py`: `_open_channel` starts a `TlsBridge` for the SVID and bundle and returns an insecure channel to its unix socket, with its own subchannel pool as now. Closing a connection closes its channel and then its bridge. The trust domain reaches the bridge from `RotatingChannel`'s arguments, which already hold it.
- Keep the per-SVID rule of ADR-0007 unchanged: one bridge and one channel per SVID, closed one second before the first certificate of the chain expires.
- A refused peer or an unreachable target makes the call fail with `UNAVAILABLE` and the bridge's reason in its details, not a bare transport error.
- `client-python/src/signet_client/workload.py`: update the module and function docstrings. They say grpc-python's hostname check refuses an SVID certificate and that no post-handshake SPIFFE ID check exists. Both stop being true.
- `client-python/tests/test_workload_spiffe_server.py`: `dial_workload` with a fake X.509 source reaches the URI-only server of T-0273 and a `GetSecret` call returns; a server of another trust domain fails the call with `UNAVAILABLE`; a rotation of the SVID still opens a new connection on the next call.
- `client-python/tests/test_workload_expiry.py` and `client-python/tests/test_rotation.py`: their servers carry a DNS name only because grpc-python needed one. Give them the URI-only certificate, so the existing expiry and rotation tests run on what signet really presents. Change nothing else in them.

## Done when

- `flai test` on the paths this task changed passes, with the new test and the existing rotation and expiry tests on the URI-only certificate.
- No test of this client gives a server certificate a DNS name to get around the hostname check.
- `flai check --strict` passes.

## Notes
