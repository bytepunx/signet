---
id: T-0165
type: task
nature: improvement
title: Reproduce the SVID expiry failure with a fake Workload API and an mTLS test server
status: done
parent: S-0044
owner: alex
created: 2026-12-07T04:44:02Z
updated: 2026-12-07T19:16:58Z
transitions:
  - to: ready
    at: 2026-12-07T19:13:37Z
    by: agent-S-0044
  - to: in-progress
    at: 2026-12-07T19:13:37Z
    by: agent-S-0044
  - to: done
    at: 2026-12-07T19:16:58Z
    by: agent-S-0044
stream: S-0044
tags: [client-typescript]
touches: [client-typescript/src/fake-workload-api.ts, client-typescript/src/rotation.test.ts]
usage:
  source: log
  seconds: 201
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 21
      output: 20323
      cache_read: 1929040
      cache_write: 49987
      cost: 0.5618
---
# T-0165 Reproduce the SVID expiry failure with a fake Workload API and an mTLS test server

## Work

Build the fixtures that show the defect, with no change to the client.

- In `client-typescript/src/fake-workload-api.ts`, serve `FetchX509SVID` on a Unix socket with `@grpc/grpc-js`, encoding responses with the `X509SVIDResponse` type `spiffe` exports. The test can push a new SVID on the open stream and can end the stream.
- Generate a test CA, a server certificate with a SPIFFE URI SAN, and short-lived client SVIDs, with `@peculiar/x509` as `workload.test.ts` does.
- Run an mTLS gRPC server that requires a client certificate signed by the CA and can drop its connections, so that the client must handshake again.
- In `client-typescript/src/rotation.test.ts`, show that a client holding `credentialsFromSVID` credentials succeeds before the SVID expires and fails on its next handshake after.

An established connection keeps working past expiry, so the test must force the new handshake. It waits for no other task.

## Done when

- `scripts/test-client-typescript.sh` passes.
- The test fails a call because the expired client certificate is refused, not for another reason such as the server certificate or the socket.
- The fake Workload API is read by the real `spiffe` client, not stubbed in memory.

## Notes
