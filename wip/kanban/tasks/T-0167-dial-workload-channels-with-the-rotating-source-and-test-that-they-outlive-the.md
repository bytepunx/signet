---
id: T-0167
type: task
nature: improvement
title: Dial workload channels with the rotating source, and test that they outlive the SVID they were dialed with
status: done
parent: S-0044
owner: alex
created: 2026-12-07T04:44:11Z
updated: 2026-12-07T19:28:42Z
transitions:
  - to: ready
    at: 2026-12-07T19:24:25Z
    by: agent-S-0044
  - to: in-progress
    at: 2026-12-07T19:24:25Z
    by: agent-S-0044
  - to: done
    at: 2026-12-07T19:28:42Z
    by: agent-S-0044
stream: S-0044
tags: [client-typescript]
touches: [client-typescript/src/workload.ts, client-typescript/src/workload.test.ts, client-typescript/src/index.ts, client-typescript/src/rotation.test.ts, client-typescript/src/fake-workload-api.ts, client-typescript/src/identity-retry.ts, client-typescript/src/pem.ts, client-typescript/src/workload-api.ts, client-typescript/src/x509source.test.ts, client-typescript/src/x509source.ts]
after: [T-0165, T-0166]
usage:
  source: log
  seconds: 257
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 29
      output: 27553
      cache_read: 2615254
      cache_write: 67769
      cost: 0.7617
---
# T-0167 Dial workload channels with the rotating source, and test that they outlive the SVID they were dialed with

## Work

Use the source in `client-typescript/src/workload.ts`. It waits for T-0165, whose fixtures it extends, and for T-0166, whose source it dials with.

- `dialWorkload` and `dialWorkloadGitOps` build their credentials with `experimental.createCertificateProviderChannelCredentials`, keeping `authorizeTrustDomainMember`.
- Their `close()` closes the channel and the source, and stays idempotent.
- Export a way for a caller who builds their own client to get rotating credentials with a `close()`.
- `workloadChannelCredentials` keeps its signature and its one fetch, since it has no way to stop a source, and its doc comment says so. TH-0058 records this choice.
- Dial errors keep today's prefixes.
- Correct the doc comments that say there is no background rotation.

## Done when

- A test in `rotation.test.ts` dials with `dialWorkload`, and with `dialWorkloadGitOps`, pushes a new SVID, waits until the first has expired, forces a new handshake, and the call succeeds.
- A test shows `close()` ends the Workload API stream.
- `scripts/test-client-typescript.sh` passes.

## Notes
