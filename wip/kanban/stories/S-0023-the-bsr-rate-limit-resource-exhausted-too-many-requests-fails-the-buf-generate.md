---
id: S-0023
type: story
nature: remediation
title: "The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out"
status: backlog
parent: E-0004
owner: alex
created: 2026-11-05T19:24:45Z
updated: 2026-12-06T18:47:41Z
transitions: []
tags: [ci]
topics: [ci, buf]
touches: [scripts/buf-generate.sh, scripts/test-buf-generate.sh, scripts/test.sh, scripts/README.md, docs/contributors/index.md, design/tech/buf.md, design/issues/I-0007-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md, design/issues/I-0005-bsr-rate-limit-fails-stub-generation-in-the-whole-suite-test-tier-when-buf-token-is-not-set.md, design/issues/summary.md]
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
      seconds: 28
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 20
          output: 7731
          cache_read: 614237
          cache_write: 35286
          cost: 0.2799
    - kind: orchestrator
      seconds: 10
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 8
          output: 67
          cache_read: 188349
          cache_write: 35411
          cost: 0.1575
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 50m
    by: flai
    at: 2026-11-05T19:24:45Z
  value: 125
  by: planner-S-0023
  at: 2026-12-06T08:32:16Z
forecast:
  duration: 2h
  delivery: 2026-12-06T21:30:00Z
  basis: "Its own forecast of 2h; 3rd in the pull order with an in-progress limit of 4, behind S-0028, S-0033, S-0036, S-0037, S-0038 and S-0022."
  by: flai
  at: 2026-12-06T18:47:41Z
---
# S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out

## Goal

This story remediates [I-0007](../../../design/issues/I-0007-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md), "The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out", and [I-0005](../../../design/issues/I-0005-bsr-rate-limit-fails-stub-generation-in-the-whole-suite-test-tier-when-buf-token-is-not-set.md), "BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set". The two are one cause: local test and close-out runs generate stubs from the BSR with no `BUF_TOKEN` in the environment. Neither issue recommends a solution yet: propose one from their instances before building it.

## Acceptance criteria
- [ ] The cause I-0007 and I-0005 describe no longer occurs, with a test that reproduces it where one fits
- [ ] I-0007 is closed with `flai issue close I-0007 --reason` saying what fixed it
- [ ] I-0005 is closed with `flai issue close I-0005 --reason` saying what fixed it

## Tasks
- T-0125 Write the test that reproduces the BSR rate limit failing scripts/buf-generate.sh
- T-0128 Make scripts/buf-generate.sh serve unchanged inputs from a cache and retry the BSR rate limit
- T-0130 Document the stub cache, the retry, and BUF_TOKEN for local and close-out runs
- T-0132 Close I-0007 and I-0005 with what fixed them

## Notes

Cost of delay inputs set by flai from I-0007. time_lost_per_cycle 50m: 25m per occurrence × 2 occurrences ÷ 1 cycle of 168h (first reported 2026-10-29T18:07:14Z, 7.1 days before this story).

### Planning

planner-S-0028 merged S-0027 into this story on 2026-11-29, as the operator asked on TH-0028: its issue, I-0005, its goal, and its two criteria are now here. S-0027 carried a time_lost_per_cycle input of 25m, from I-0005. It is not added to this story's 50m, because the inputs are the operator's.

Cause, from the issues' instances. Every plugin in the `buf.gen.yaml` of the server and of five clients is a `remote:` plugin, which runs on the BSR. The schema is a local directory, so the BSR is needed only for the plugins. With no `BUF_TOKEN`, every call is anonymous and rate limited per source. A close-out runs the whole suite, and a change to any script or workflow selects every component, so one close-out makes at least six generate calls, and the limit is hit on retries too (I-0007's second instance: four close-outs in 30 minutes all failed). Setting `BUF_TOKEN` in the environment of flai serve cleared it once (D-0024, S-0031), but it was unset again by S-0035 (I-0007's fifth instance), and that environment is the operator's host, not this repository.

Proposed fix, in the repository only, so that it does not depend on that host (the plan thread asks the operator to confirm it):

- `scripts/buf-generate.sh` caches its output, keyed by the schema, the template, the arguments, and the buf image, in a folder inside the git common directory that every worktree shares. A close-out then reaches the BSR only after a schema or template change.
- The same script retries a `resource_exhausted` failure with a wait, and on the last failure says that the token is missing.
- A fake-docker test reproduces the failure and the fix. Plugin versions are already pinned, which is what makes a cache key sound.

Alternatives not planned, with why: local plugins in the buf image or a custom image (large change to six components, and the BSR-hosted plugin set is pinned on purpose, `design/tech/buf.md`); committing every client's stubs (S-0020 chose not to); a retry alone (the anonymous limit outlasts a close-out's minutes); only documenting `BUF_TOKEN` (already tried, D-0024; not a repository fix).

Touches, and where each came from:

- `scripts/buf-generate.sh`: layout and design. `flai touches suggest` listed nothing for the story (it declared none), and from this path alone it found no file changed with it often enough (1 of 333 commits). The script is the one place every generating test calls.
- `scripts/test-buf-generate.sh`: layout. The new test, in the style of `scripts/test-ensure-client-elixir-image.sh`.
- `scripts/test.sh`, `scripts/README.md`: layout. The suite runs each script test, and the README lists each script.
- `docs/contributors/index.md`, `design/tech/buf.md`: design. They describe regenerating stubs and what buf is used for.
- `design/issues/I-0007-...md`, `design/issues/I-0005-...md`, `design/issues/summary.md`: declared by the criteria, which close both issues.
- No folder touch is kept: every path is a file a task names.

`after`: none. S-0028 and S-0037 change some of the same files (`scripts/test.sh`, `scripts/README.md`); the trial merge judges that, and this story reads nothing they write.

Figures:

- Forecast 2h, delivery 2026-12-06T11:00:00Z. flai gave 3m, the median of four done remediation stories with no touches; with nine touches and four tasks it is too low. S-0020 changed every `buf.gen.yaml` and was forecast at 3h; this changes one script and its test.
- Cost of delay value 125 USD a week, as `flai cod` computed it: 50m of time lost per 168h cycle at 150 USD an hour. I left it as computed. The operator may raise the input to 1h15m, as planner-S-0028 recommended on TH-0028; the value then follows.
