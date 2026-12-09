---
id: D-0074
title: The Python client still ends a call cut at its SVID's expiry with CANCELLED, although ADR-0009 says UNAVAILABLE, because the channel closes first and ADR-0009 was accepted before the code settled
kind: decision
sources: [S-0073]
topics: [python, client-python, grpc, security]
paths: [client-python/README.md, docs/users/index.md, design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md, design/adrs/0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md, client-python/src/signet_client/_tls_bridge.py]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0074 The Python client still ends a call cut at its SVID's expiry with CANCELLED, although ADR-0009 says UNAVAILABLE, because the channel closes first and ADR-0009 was accepted before the code settled

In S-0073, T-0247 added the server certificate's whole verified chain (leaf to anchor) to the Python TLS bridge, read with ssl's public `get_verified_chain` on Python 3.13 and the private `_sslobj` one before, and refuses a connection whose chain cannot be read. The bridge's margin is one full second for the server's expiry and half a second after the SVID's, so the channel still closes first at the SVID and the call ends `CANCELLED` (ADR-0007). Only the server's expiry ends calls with `UNAVAILABLE`.

ADR-0009's Python bullet and its consequences say a cut at the SVID's expiry now gives `UNAVAILABLE` instead of `CANCELLED`. The code keeps `CANCELLED` there, and `client-python/README.md` and `docs/users/index.md` say so. ADR-0009 is accepted, so it was left as written. A later story that reads the ADR and the code differently should follow the code and the user documentation, and correct the ADR only by a superseding ADR.

The same ADR records that Rust gives `UNKNOWN` for a call cut in flight (tonic maps an h2 error with no reason to it) and `UNAVAILABLE` for a refused connect.

Source: S-0073, `wip/archive/agents/S-0073.md`, Decisions.
