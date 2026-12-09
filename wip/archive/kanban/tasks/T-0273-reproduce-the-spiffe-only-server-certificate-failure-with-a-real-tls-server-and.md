---
id: T-0273
type: task
nature: research
title: Reproduce the SPIFFE-only server certificate failure with a real TLS server and record the chosen fix as an ADR
status: done
parent: S-0075
owner: alex
created: 2026-12-09T04:25:52Z
updated: 2026-12-09T04:43:49Z
transitions:
  - to: ready
    at: 2026-12-09T04:40:38Z
    by: agent-S-0075
  - to: in-progress
    at: 2026-12-09T04:40:38Z
    by: agent-S-0075
  - to: done
    at: 2026-12-09T04:43:49Z
    by: agent-S-0075
stream: S-0075
tags: [client-python]
touches: [client-python/tests/uri_only_server.py, client-python/tests/test_uri_only_server.py, design/adrs/README.md, design/adrs/0010-the-python-workload-client-makes-its-tls-connection-to-signet-in-a-bridge-that.md]
usage:
  source: log
  seconds: 191
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 26
      output: 11544
      cache_read: 2093031
      cache_write: 37481
      cost: 0.4747
---
# T-0273 Reproduce the SPIFFE-only server certificate failure with a real TLS server and record the chosen fix as an ADR

## Work

Settle what I-0051 left open: why `dial_workload` cannot connect, and which fix to build.

- Add `client-python/tests/uri_only_server.py`: a real TLS gRPC front that requires a client certificate and presents a server certificate with one SPIFFE URI SAN and no DNS, IP, or common name, as signet's workload certificate does. Reuse the shape of the TLS front in `client-python/tests/test_workload_expiry.py`, which gives its server certificate a DNS name because grpc-python needs one.
- Add `client-python/tests/test_uri_only_server.py`, a characterisation test of the installed grpcio against that server. It asserts that `grpc.secure_channel` fails with the hostname error, that `grpc.ssl_target_name_override` changes nothing, and that grpcio offers no peer-verification hook (check `grpc` and `grpc.experimental` for one). The test passes while the gap exists, and its docstring names the grpcio version.
- Write the ADR, with the next free number in `design/adrs/`, and list it in `design/adrs/README.md`. Its decision follows what the thread on S-0075 settled. The recommendation is a per-connection TLS bridge inside `dial_workload`: Python's `ssl` makes the mTLS connection, a check of the peer's SPIFFE URI SAN against the trust domain replaces the hostname check, and grpc connects to the bridge over a private unix socket. Alternatives to weigh in it: a DNS name on signet's SVID through the ClusterSPIFFEID with `ssl_target_name_override`; xDS credentials; leaving the limit documented.

Nothing in this task changes `client-python/src`, so the layers after it read its test server and its decision.

## Done when

- The test server and the characterisation test exist and pass under `flai test` on their paths.
- The ADR is accepted, names I-0051, and says what the bridge does about the server certificate's expiry (I-0047, S-0073).
- `flai check --strict` passes.

## Notes
