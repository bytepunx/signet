---
id: S-0044
type: story
nature: improvement
title: The TypeScript client's dialWorkload fetches one SVID per dial and never rotates it, so a long-lived channel fails with bad certificate once the SVID expires
status: backlog
owner: alex
created: 2026-12-07T04:40:12Z
updated: 2026-12-07T04:46:18Z
transitions: []
tags: [client-typescript]
touches: [client-typescript/README.md, client-typescript/src/workload.ts, client-typescript/src/workload.test.ts, client-typescript/src/index.ts, client-typescript/src/x509source.ts, client-typescript/src/x509source.test.ts, client-typescript/src/fake-workload-api.ts, client-typescript/src/rotation.test.ts, client-typescript/package.json, client-typescript/package-lock.json, client-typescript/examples/gitops-workload/main.ts, design/tech/grpc-typescript.md, design/tech/README.md]
after: [S-0042]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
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
      seconds: 48
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 20
          output: 127
          cache_read: 557006
          cache_write: 90272
          cost: 0.4232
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
  delivery: 2026-12-07T06:45:00Z
  basis: "flai forecast gave 13m from size 15; raised to 40m for new TLS test fixtures, a new rotating source, and four tasks in three layers. Delivery assumes S-0042 is accepted soon after 04:45Z."
  by: planner-S-0044
  at: 2026-12-07T04:44:34Z
---
# S-0044 The TypeScript client's dialWorkload fetches one SVID per dial and never rotates it, so a long-lived channel fails with bad certificate once the SVID expires

## Goal

`@bytepunx/signet-client` (TypeScript) 0.9.0's `dialWorkload` and `dialWorkloadGitOps` fetch one X.509 SVID per dial and hold it as static PEM, with no background rotation. A channel kept open past the SVID's expiry then fails with "bad certificate". In authstar this broke keep's and tower's signet write clients (authstar I-0077, S-0091), and each service's bundle-read channel is exposed in the same way (authstar S-0099). Both work around it by dialing again per call. Make the TypeScript client rotate the SVID it presents, as the Rust crate's `X509Source` does, so a long-lived channel keeps working across SVID rotation.

## Acceptance criteria
- [ ] A channel from `dialWorkload` or `dialWorkloadGitOps` keeps working after the SVID it was dialed with expires, with a test that reproduces the expiry
- [ ] The TypeScript client's README says how SVID rotation works, and a client-typescript release carries the change

## Tasks
- T-0165 Reproduce the SVID expiry failure with a fake Workload API and an mTLS test server
- T-0166 Add an X.509 source that follows the Workload API stream and feeds grpc-js a rotating certificate provider
- T-0167 Dial workload channels with the rotating source, and test that they outlive the SVID they were dialed with
- T-0168 Document how SVID rotation works in the TypeScript client, and record the grpc-js API it rests on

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

Open on TH-0058: criterion 2's release clause cannot be ticked before acceptance. Dropping it is the operator's.

What the code showed: `fetchFirstX509SVID` returns on the stream's first response, so no rotation is ever read. `@grpc/grpc-js` 1.14.4 builds each new handshake from a certificate provider's latest values. An established connection keeps its certificate, so the failure shows on the next handshake.
