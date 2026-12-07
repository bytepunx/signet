---
id: S-0044
type: story
nature: improvement
title: The TypeScript client's dialWorkload fetches one SVID per dial and never rotates it, so a long-lived channel fails with bad certificate once the SVID expires
status: done
owner: alex
created: 2026-12-07T04:40:12Z
updated: 2026-12-07T21:27:23Z
transitions:
  - to: ready
    at: 2026-12-07T19:13:01Z
    by: alex
  - to: in-progress
    at: 2026-12-07T19:13:06Z
    by: agent-S-0044
  - to: review
    at: 2026-12-07T19:38:10Z
    by: agent-S-0044
  - to: in-progress
    at: 2026-12-07T19:56:56Z
    by: alex
  - to: review
    at: 2026-12-07T20:48:52Z
    by: agent-S-0044
  - to: in-progress
    at: 2026-12-07T21:07:57Z
    by: alex
  - to: review
    at: 2026-12-07T21:21:39Z
    by: agent-S-0044
  - to: done
    at: 2026-12-07T21:27:23Z
    by: alex
blocked:
  - from: 2026-12-07T21:13:36Z
    until: 2026-12-07T21:21:01Z
    reason: awaiting the operator on TH-0063
tags: [client-typescript]
touches: [client-typescript/README.md, client-typescript/src/workload.ts, client-typescript/src/workload.test.ts, client-typescript/src/index.ts, client-typescript/src/x509source.ts, client-typescript/src/x509source.test.ts, client-typescript/src/fake-workload-api.ts, client-typescript/src/rotation.test.ts, client-typescript/package.json, client-typescript/package-lock.json, client-typescript/examples/gitops-workload/main.ts, design/tech/grpc-typescript.md, design/tech/README.md, design/adrs/0002-the-typescript-client-follows-the-spiffe-workload-api-stream-over-node-http2-so.md, design/adrs/README.md, client-typescript/src/identity-retry.ts, client-typescript/src/pem.ts, client-typescript/src/workload-api.ts, design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md, design/issues/summary.md, design/issues/I-0035-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md, client-typescript/src/client.ts, client-typescript/src/rotating-channel.ts, design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md, scripts/lint-md.sh, scripts/test-lint-md.sh, design/issues/I-0037-the-markdown-lint-reads-the-git-ignored-cache-folder-so-it-fails-in-any.md, design/issues/I-0038-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md, design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md, design/issues/I-0039-client-typescript-releases-fail-with-e404-at-npm-publish-so-npm-still-serves-0.md]
after: [S-0042]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 4922
  priced_by: harness
  turns:
    - day: 2026-12-07
      ceremony: 1
      test_runs: 4
      hand_edits: 5
      work: 103
  models:
    - model: claude-sonnet-5-5
      input: 370
      output: 273435
      cache_read: 34885254
      cache_write: 830737
      cost: 9.1487
  strategic:
    - kind: planner
      seconds: 362
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 26
          output: 17019
          cache_read: 597700
          cache_write: 78117
          cost: 0.0243
        - model: claude-sonnet-5-5
          input: 138
          output: 31055
          cache_read: 11767489
          cache_write: 178858
          cost: 3.9483
    - kind: orchestrator
      seconds: 170
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 81
          output: 687
          cache_read: 1988350
          cache_write: 388207
          cost: 1.5455
cost_of_delay:
  inputs:
    time_lost_per_cycle: 30m
    by: orchestrator
    at: 2026-12-07T04:45:31Z
  value: 75
  by: planner-S-0044
  at: 2026-12-07T04:46:18Z
forecast:
  duration: 40m
  delivery: 2026-12-07T21:09:00Z
  basis: "Its own forecast of 40m; 2nd in the pull order with an in-progress limit of 4, behind S-0043."
  by: flai
  at: 2026-12-07T19:12:21Z
---
# S-0044 The TypeScript client's dialWorkload fetches one SVID per dial and never rotates it, so a long-lived channel fails with bad certificate once the SVID expires

## Goal

`@bytepunx/signet-client` (TypeScript) 0.9.0's `dialWorkload` and `dialWorkloadGitOps` fetch one X.509 SVID per dial and hold it as static PEM, with no background rotation. A channel kept open past the SVID's expiry then fails with "bad certificate". In authstar this broke keep's and tower's signet write clients (authstar I-0077, S-0091), and each service's bundle-read channel is exposed in the same way (authstar S-0099). Both work around it by dialing again per call. Make the TypeScript client rotate the SVID it presents, as the Rust crate's `X509Source` does, so a long-lived channel keeps working across SVID rotation.

## Acceptance criteria
- [x] A channel from `dialWorkload` or `dialWorkloadGitOps` keeps working after the SVID it was dialed with expires, with a test that reproduces the expiry
- [x] The TypeScript client's README says how SVID rotation works

## Tasks
- T-0165 Reproduce the SVID expiry failure with a fake Workload API and an mTLS test server
- T-0166 Add an X.509 source that follows the Workload API stream and feeds grpc-js a rotating certificate provider
- T-0167 Dial workload channels with the rotating source, and test that they outlive the SVID they were dialed with
- T-0168 Document how SVID rotation works in the TypeScript client, and record the grpc-js API it rests on
- T-0173 Move each workload connection to every new SVID, and carry no call on an expired one
- T-0174 Document that connections rotate and nothing uses an expired SVID
- T-0177 Leave the git-ignored .cache folder out of the markdown lint

## Notes

Raised by authstar's operator (authstar TH-0173), from the planners of authstar's S-0091 and S-0099.

### Planning

Touches, none declared before. `flai touches suggest`, seeded with `client-typescript/src` and the client's README, listed `package.json`, `package-lock.json`, `buf.gen.yaml`, and other clients' READMEs.

| Touch | From |
|-------|------|
| `client-typescript/README.md` | criteria |
| `client-typescript/src/workload.ts` | goal |
| `client-typescript/package.json`, `package-lock.json` | co-change; the `@grpc/grpc-js` floor rises |
| `workload.test.ts`, `index.ts`, `examples/gitops-workload/main.ts` | layout |
| `x509source.ts`, `x509source.test.ts`, `fake-workload-api.ts`, `rotation.test.ts` under `client-typescript/src` | layout; new files |
| `design/tech/grpc-typescript.md`, `design/tech/README.md` | design; `design/tech` records each dependency |

Left out: `buf.gen.yaml` and the other clients, since no schema or other client changes. `CHANGELOG.md` is no longer maintained (ADR-0001). No folder touch.

`after: S-0042`: criterion 2 asks for a `client-typescript` release, and this story reads the release workflow S-0042 writes, `.github/workflows/release-client-typescript.yml`, which publishes with an npm that does trusted publishing. Without it the release reaches no registry.

Forecast: `flai forecast` gave 13m (50 s per unit, size 15, over 4 stories). Raised to 40m: the story builds a fake Workload API and an mTLS server, adds a source with reconnects, and runs the Docker test tier in each of four tasks. Delivery is 40m times flai's cycle factor of 2.9 from S-0042's forecast end.

Cost of delay: 75 USD a week stands as `flai cod` gave it, from `time_lost_per_cycle: 30m` at 150 USD an hour. The orchestrator set that input on TH-0058.

TH-0058: criterion 2's release clause could not be ticked before acceptance. The operator agreed to drop it (TH-0058, TH-0063).

What the code showed: `fetchFirstX509SVID` returns on the stream's first response, so no rotation is ever read. `@grpc/grpc-js` 1.14.4 builds each new handshake from a certificate provider's latest values. An established connection keeps its certificate, so the failure shows on the next handshake.

### Delivery

Criterion 2 ended with "and a client-typescript release carries the change" until the operator agreed to cut it (TH-0063). The release is S-0047's. A publish fails until npm's upload is fixed: every `client-typescript` release since 0.9.0 got `E404` (I-0039).

Checked against a real SPIRE 1.12.4 agent in disposable containers, on top of the tests, with a Node stand-in for signet: a dialed client moved to new SVIDs with no failed call, cut a held call a second before its SVID expired, made no handshake while the agent was down past the expiry, recovered when it returned, and the process exited with its sources open.

Nothing was verified in the story's kluster namespace: its deploy installs the server chart, and this story changes only the TypeScript client.

For callers (ADR-0003): a stream or restart lock still open when its connection's certificate expires now fails. `workloadChannelCredentials` and `credentialsFromSVID`, released in 0.9.0, are removed; `dialWorkloadClient` replaces both. As an `improvement` the story publishes as a patch after 0.10.2, which a `^0.9.0` dependency does not take, so nobody gets the removal without choosing it.

The server still serves a connection after its client certificate expires (I-0038). This story does not change the server.

T-0177 fixed the markdown lint, which read the ignored `.cache/` folder and would have failed the close-out (I-0037, closed).

- 2026-12-07T19:56:56Z: moved to in-progress: The typescript client needs to be updated to implement SVID rotation rather than relying on expired SVIDs to continue working. We should also not support expired SVIDs as this is an attack vector rather than a "feature"
- 2026-12-07T21:07:57Z: moved to in-progress: Criteria is still unmet
