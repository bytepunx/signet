---
id: ADR-0002
title: "The TypeScript client follows the SPIFFE Workload API stream over node:http2, so a rotating SVID source never keeps the process alive"
status: accepted
date: 2026-12-07
supersedes: []
superseded_by: []
---

# ADR-0002 The TypeScript client follows the SPIFFE Workload API stream over node:http2, so a rotating SVID source never keeps the process alive

## Context

`dialWorkload` read one X.509 SVID per dial, so a long-lived channel was refused at its
first handshake after that SVID expired (S-0044). Rotating it means holding the Workload
API's `FetchX509SVID` stream open for as long as the connection lives.

`spiffe`, the Workload API library the client uses, runs on `@grpc/grpc-js`. grpc-js keeps
the Node process alive while any call is open and offers no way to opt out. A script or Job
that dials, makes its calls, and never calls `close()` exits today. With the stream held
through `spiffe` it would hang.

## Decision

The TypeScript client reads `FetchX509SVID` over `node:http2`, whose session it can unref, and keeps `spiffe` for the message types and certificate parsing.

The source feeds grpc-js through its experimental `CertificateProvider` interface, so each
new TLS handshake presents the SVID that is current then.

## Consequences

- A process holding an open source exits when its own work is done.
- The client owns the gRPC framing of one server-streaming call: the five-byte message
  prefix and the status in headers or trailers. Compressed messages are refused.
- `grpc-js` marks the certificate provider API experimental, so a minor release may change
  it. The tests make a real rotation against a real handshake, which would catch that.

## Alternatives considered

- Hold the stream through `spiffe` and require `close()`: breaks every caller that relies
  on the process exiting.
- Fetch a new SVID on an unrefed timer, ending each stream after one message: keeps
  `spiffe`, but misses a rotation or a trust bundle change until the next fetch.
- Run the `spiffe` stream in an unrefed worker thread: a second thread and a message
  protocol to save about seventy lines.
