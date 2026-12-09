---
id: I-0045
title: The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry
class: defect
status: closed
count: 1
first_reported: 2026-12-08T03:23:47Z
last_reported: 2026-12-08T03:23:47Z
updated: 2026-12-09T01:41:21Z
---

# I-0045 The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry

## Description
The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry

## Instances

### 2026-12-08T03:23:47Z
Story: S-0063.
Found by S-0063's check of the clients (T-0219), reading code; not run. dial_workload (client-python/src/signet_client/workload.py) copies the SVID into static grpc.ssl_channel_credentials, so every reconnect presents that certificate. signet's server now closes a workload connection when the client certificate expires (ADR-0004), and refuses the expired certificate on the next handshake: calls fail, and a watch (restart.py) retries for ever without reporting, until the caller dials again. A held restart lock reports LockLostError. Nothing in the client closes a connection or refuses an expired SVID itself.

## Remediation

Story S-0071 remediates this issue, created from it at 2026-12-09T00:36:52Z.
Closed 2026-12-09T01:41:21Z: S-0071: dial_workload now returns a channel that holds one connection per SVID, moves new calls to each rotated SVID, and makes no call on an expired one (ADR-0007, client-python/src/signet_client/_rotation.py). client-python/tests/test_workload_expiry.py holds one channel across an SVID's expiry with real TLS handshakes; it fails against the old workload.py. The server certificate's expiry is still I-0047's.
