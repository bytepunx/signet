---
id: T-0173
type: task
nature: improvement
title: Move each workload connection to every new SVID, and carry no call on an expired one
status: in-progress
parent: S-0044
owner: alex
created: 2026-12-07T20:00:00Z
updated: 2026-12-07T20:00:04Z
transitions:
  - to: ready
    at: 2026-12-07T20:00:04Z
    by: agent-S-0044
  - to: in-progress
    at: 2026-12-07T20:00:04Z
    by: agent-S-0044
stream: S-0044
tags: [client-typescript]
touches: [client-typescript/src/rotating-channel.ts, client-typescript/src/x509source.ts, client-typescript/src/x509source.test.ts, client-typescript/src/workload.ts, client-typescript/src/workload.test.ts, client-typescript/src/rotation.test.ts, client-typescript/src/fake-workload-api.ts, client-typescript/src/pem.ts, client-typescript/src/index.ts, client-typescript/src/client.ts, client-typescript/package.json, client-typescript/package-lock.json]
usage:
  source: log
  seconds: 962
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 34
      output: 32596
      cache_read: 3093952
      cache_write: 80173
      cost: 0.9011
---
# T-0173 Move each workload connection to every new SVID, and carry no call on an expired one

## Work

TH-0061: the client must rotate, and must never use an expired SVID.

- `X509Source` rejects an SVID the Workload API sends already expired, and tells a subscriber of each new one with its expiry.
- A grpc-js `Channel` for dialed clients keeps one underlying channel per SVID. A new SVID takes new calls at once. The old channel closes when its calls end.
- At the expiry of either end's certificate, calls still running are cancelled and the connection is closed. With no unexpired SVID, a call fails without any handshake.
- A generic dial serves any generated client. Remove `workloadChannelCredentials`, `credentialsFromSVID`, and `rotatingWorkloadChannelCredentials`, which cannot enforce expiry.
- Drop the experimental certificate provider API, and the `@grpc/grpc-js` floor raise it needed.

It waits for no other task.

## Done when

- A test shows the next call after a rotation presents the new SVID, with no connection dropped.
- Tests show a call in flight is cut at the expiry, and that no call or handshake uses an expired SVID when none replaces it.
- `scripts/test-client-typescript.sh` passes.

## Notes
