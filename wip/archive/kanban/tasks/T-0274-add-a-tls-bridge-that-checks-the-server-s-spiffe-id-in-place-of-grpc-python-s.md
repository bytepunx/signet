---
id: T-0274
type: task
nature: remediation
title: Add a TLS bridge that checks the server's SPIFFE ID in place of grpc-python's hostname check
status: done
parent: S-0075
owner: alex
created: 2026-12-09T04:26:00Z
updated: 2026-12-09T04:51:40Z
transitions:
  - to: ready
    at: 2026-12-09T04:44:08Z
    by: agent-S-0075
  - to: in-progress
    at: 2026-12-09T04:44:08Z
    by: agent-S-0075
  - to: done
    at: 2026-12-09T04:51:40Z
    by: agent-S-0075
stream: S-0075
tags: [client-python]
touches: [client-python/src/signet_client/_tls_bridge.py, client-python/tests/test_tls_bridge.py, client-python/tests/uri_only_server.py, design/adrs/0010-the-python-workload-client-makes-its-tls-connection-to-signet-in-a-bridge-that.md]
after: [T-0273]
usage:
  source: log
  seconds: 452
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 27
      output: 12230
      cache_read: 2217444
      cache_write: 39709
      cost: 0.5029
---
# T-0274 Add a TLS bridge that checks the server's SPIFFE ID in place of grpc-python's hostname check

## Work

Build the bridge the ADR of T-0273 chose, as a module with no link to `dial_workload` yet. It waits for T-0273 because it reads that task's test server and its decision.

- `client-python/src/signet_client/_tls_bridge.py`: a `TlsBridge` for one SVID and trust bundle. It listens on a unix socket in a private directory (mode 0700, removed on close), and for each connection grpc makes it opens a TLS connection to the target with Python's `ssl`: the client SVID chain and key, the trust bundle's certificates as the only roots, the hostname check off. After the handshake it takes the peer's leaf certificate and refuses the connection unless it has exactly one URI SAN, a SPIFFE ID, that is a member of the trust domain, as go-spiffe's `AuthorizeMemberOf` does. It then copies bytes both ways until either end closes.
- Closing the bridge closes its listener, its sockets, and its directory, and ends every connection copied through it.
- A target that cannot be reached, a handshake that fails, or a refused peer closes the grpc side at once, so grpc reports `UNAVAILABLE` and not a hang. The refusal reason is kept where a caller can read it for the error message.
- Private keys are written nowhere: `ssl` loads them from memory-backed or temporary files removed at once, and the code says which (check what `ssl.SSLContext.load_cert_chain` accepts and pick the way that leaves no key on disk longer than the call).
- `client-python/tests/test_tls_bridge.py`: with the test server of T-0273, a client through the bridge connects to a URI-only certificate; a server from another trust domain, a certificate with a DNS SAN and no URI, one with two URIs, and a chain that the bundle does not validate are each refused; closing the bridge ends a connection copied through it; no thread or socket stays open after close.

The bridge is not wired into the channel here, so `client-python/src/signet_client/_rotation.py` and `workload.py` stay as they are for the next task.

## Done when

- The tests above pass under `flai test` on the paths this task changed.
- The unix socket directory is private and gone after close, which a test asserts.
- `flai check --strict` passes.

## Notes
