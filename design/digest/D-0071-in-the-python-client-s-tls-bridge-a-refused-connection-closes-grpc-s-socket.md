---
id: D-0071
title: In the Python client's TLS bridge a refused connection closes grpc's socket before the HTTP/2 handshake, because a GOAWAY makes grpc report READY and retry
kind: cause
sources: [S-0075, I-0051]
topics: [client-python, python, grpc, security]
paths: [client-python/src/signet_client/_tls_bridge.py, client-python/src/signet_client/_rotation.py, design/adrs/0010-the-python-workload-client-makes-its-tls-connection-to-signet-in-a-bridge-that.md]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0071 In the Python client's TLS bridge a refused connection closes grpc's socket before the HTTP/2 handshake, because a GOAWAY makes grpc report READY and retry

When the bridge of `dial_workload` refuses a peer, an unreachable target, or a failed handshake, it must close the grpc side of the connection before the HTTP/2 handshake. A GOAWAY frame that carries the reason makes grpc-python report the channel READY and then retry, so a call hangs to its deadline instead of failing `UNAVAILABLE`.

The cost is that grpc reports a closed socket and nothing more. The bridge therefore keeps the reason in `refusal` and logs it, and `RotatingChannel` adds it to the error of a synchronous call. ADR-0010 says what the bridge does; this entry keeps why it does not send a GOAWAY. S-0075 corrected the ADR to say one thread per connection and the early close before anyone else read it.

Source: S-0075, `wip/archive/agents/S-0075.md`, Decisions; I-0051.
