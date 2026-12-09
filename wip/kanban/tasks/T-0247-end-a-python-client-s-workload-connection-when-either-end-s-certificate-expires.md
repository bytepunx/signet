---
id: T-0247
type: task
nature: remediation
title: End a Python client's workload connection when either end's certificate expires
status: in-progress
parent: S-0073
owner: alex
created: 2026-12-09T00:40:42Z
updated: 2026-12-09T09:27:27Z
transitions:
  - to: ready
    at: 2026-12-09T09:27:27Z
    by: agent-S-0073
  - to: in-progress
    at: 2026-12-09T09:27:27Z
    by: agent-S-0073
stream: S-0073
tags: [client-python]
touches: [client-python/src/signet_client/workload.py, client-python/src/signet_client/_rotation.py, client-python/src/signet_client/expiry.py, client-python/tests/test_rotation.py, client-python/tests/test_workload_expiry.py, client-python/pyproject.toml, client-python/README.md]
after: [T-0240]
---
# T-0247 End a Python client's workload connection when either end's certificate expires

## Work

- Waits for T-0240, whose ADR gives the rule and the mechanism.
- Start from S-0071's channel in `client-python/src/signet_client/_rotation.py`, which opens a connection per SVID and ends it at that SVID's expiry. Add the server certificate's expiry only.
- Bound each connection by the earlier expiry of the client's SVID and the server's chain, by the route the ADR names. Put a new module in `expiry.py` only if the route needs one.
- Say so in `client-python/README.md`.

## Done when

- A test with a real handshake holds a connection across the server certificate's expiry, with the client's SVID still valid: calls on it fail, and nothing is delivered after it. The test fails without the change.
- A call made afterwards reaches a server that presents a new certificate.
- `flai test client-python` passes.

## Notes
