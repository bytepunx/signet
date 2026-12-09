---
id: T-0242
type: task
nature: remediation
title: End a Go client's workload connection when either end's certificate expires
status: backlog
parent: S-0073
owner: alex
created: 2026-12-09T00:40:34Z
updated: 2026-12-09T00:40:34Z
transitions: []
stream: S-0073
tags: [client-go]
touches: [client-go/client.go, client-go/expiry.go, client-go/expiry_test.go, client-go/README.md]
after: [T-0240]
---
# T-0242 End a Go client's workload connection when either end's certificate expires

## Work

- Waits for T-0240, whose ADR gives the rule and the mechanism.
- In `DialWorkload`, bound each connection by the earlier expiry of the client's SVID and the server's verified chain. `server/internal/server/expiry.go` does the server's side of this with wrapped transport credentials: a timer closes the connection, and each read and write checks the wall clock.
- Refuse a handshake when the current SVID has expired. A later reconnect takes the current SVID and the server's current certificate.
- Say so in `client-go/README.md`.

## Done when

- A test with a real handshake holds a unary channel and a watch across the server certificate's expiry, with the client's SVID still valid: both end, and nothing is delivered after it. The test fails without the change.
- The same channel connects again to a server that presents a new certificate.
- `flai test client-go` passes.

## Notes
