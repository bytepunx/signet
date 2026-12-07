---
id: T-0166
type: task
nature: improvement
title: Add an X.509 source that follows the Workload API stream and feeds grpc-js a rotating certificate provider
status: done
parent: S-0044
owner: alex
created: 2026-12-07T04:44:06Z
updated: 2026-12-07T19:24:15Z
transitions:
  - to: ready
    at: 2026-12-07T19:17:00Z
    by: agent-S-0044
  - to: in-progress
    at: 2026-12-07T19:17:00Z
    by: agent-S-0044
  - to: done
    at: 2026-12-07T19:24:15Z
    by: agent-S-0044
stream: S-0044
tags: [client-typescript]
touches: [client-typescript/src/x509source.ts, client-typescript/src/x509source.test.ts, client-typescript/package.json, client-typescript/package-lock.json]
usage:
  source: log
  seconds: 435
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 48
      output: 46136
      cache_read: 4379132
      cache_write: 113476
      cost: 1.2754
---
# T-0166 Add an X.509 source that follows the Workload API stream and feeds grpc-js a rotating certificate provider

## Work

Add `client-typescript/src/x509source.ts`, the counterpart of the Rust crate's `X509Source`.

- Read every response of the `fetchX509SVID` stream, not the first alone, and keep the latest certificate chain, key, and trust bundle.
- Open the stream again, with backoff, when it ends or fails. Keep the last SVID meanwhile.
- Implement the `experimental.CertificateProvider` interface of `@grpc/grpc-js` for the identity and the CA. A listener added later gets the latest values at once.
- `close()` cancels the stream and any pending retry. The source runs until then, whether or not a listener is registered: grpc-js removes its listeners when a channel goes idle.
- The source never keeps the process alive once the first SVID has arrived. The first fetch keeps today's "no identity issued" retry and its keep-alive.
- Raise the `@grpc/grpc-js` floor in `package.json` to the first version that exports `createCertificateProviderChannelCredentials`, and update the lock file.

Test it in `x509source.test.ts` against an in-memory Workload API client, so it waits for no other task.

## Done when

- Tests cover a rotation pushed on the stream, a stream that fails and is opened again, a late listener, and `close()`.
- A test shows a process holding an open source can still exit.
- `scripts/test-client-typescript.sh` passes.

## Notes
