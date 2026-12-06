---
id: S-0023
type: story
nature: remediation
title: "The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out"
status: done
parent: E-0004
owner: alex
created: 2026-11-05T19:24:45Z
updated: 2026-12-06T22:44:53Z
transitions:
  - to: ready
    at: 2026-12-06T21:39:19Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-06T22:14:37Z
    by: agent-S-0023
  - to: review
    at: 2026-12-06T22:38:12Z
    by: agent-S-0023
  - to: done
    at: 2026-12-06T22:44:53Z
    by: alex
tags: [ci]
topics: [ci, buf]
touches: [scripts/buf-generate.sh, scripts/test-buf-generate.sh, scripts/test.sh, scripts/README.md, docs/contributors/index.md, design/tech/buf.md, design/issues/I-0007-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md, design/issues/I-0005-bsr-rate-limit-fails-stub-generation-in-the-whole-suite-test-tier-when-buf-token-is-not-set.md, design/issues/summary.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1422
  priced_by: harness
  turns:
    - day: 2026-12-06
      ceremony: 1
      hand_edits: 2
      work: 51
  models:
    - model: claude-sonnet-5-5
      input: 146
      output: 57981
      cache_read: 11050265
      cache_write: 240063
      cost: 2.5801
  strategic:
    - kind: planner
      seconds: 69
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 32
          output: 14851
          cache_read: 876935
          cache_write: 102064
          cost: 0.6445
    - kind: orchestrator
      seconds: 43
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 31
          output: 217
          cache_read: 735502
          cache_write: 197160
          cost: 0.6428
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1h15m
    by: alex
    at: 2026-12-06T18:47:48Z
  value: 187.5
  by: planner-S-0023
  at: 2026-12-06T18:48:25Z
forecast:
  duration: 2h
  delivery: 2026-12-07T21:04:00Z
  basis: "Its own forecast of 2h; 1st in the pull order with an in-progress limit of 4, behind S-0022, S-0036, S-0037 and S-0039."
  by: flai
  at: 2026-12-06T21:44:49Z
finalized:
  by: alex
  at: 2026-12-06T21:37:23Z
---
# S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out

## Goal

This story remediates [I-0007](../../../design/issues/I-0007-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md), "The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out", and [I-0005](../../../design/issues/I-0005-bsr-rate-limit-fails-stub-generation-in-the-whole-suite-test-tier-when-buf-token-is-not-set.md), "BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set". The two are one cause: local test and close-out runs generate stubs from the BSR with no `BUF_TOKEN` in the environment. Neither issue recommends a solution yet: propose one from their instances before building it.

## Acceptance criteria
- [x] The cause I-0007 and I-0005 describe no longer occurs, with a test that reproduces it where one fits
- [x] I-0007 is closed with `flai issue close I-0007 --reason` saying what fixed it
- [x] I-0005 is closed with `flai issue close I-0005 --reason` saying what fixed it

## Tasks
- T-0125 Write the test that reproduces the BSR rate limit failing scripts/buf-generate.sh
- T-0128 Make scripts/buf-generate.sh serve unchanged inputs from a cache and retry the BSR rate limit
- T-0130 Document the stub cache, the retry, and BUF_TOKEN for local and close-out runs
- T-0132 Close I-0007 and I-0005 with what fixed them

## Notes

Cost of delay inputs set by flai from I-0007. time_lost_per_cycle 50m: 25m per occurrence × 2 occurrences ÷ 1 cycle of 168h (first reported 2026-10-29T18:07:14Z, 7.1 days before this story).

### Planning

planner-S-0028 merged S-0027 into this story on 2026-11-29, as the operator asked on TH-0028: its issue, I-0005, its goal, and its two criteria are now here. S-0027 carried a time_lost_per_cycle input of 25m, from I-0005. On 2026-12-06 the operator set this story's `time_lost_per_cycle` to 1h15m, the sum of the two, and cancelled S-0027.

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
- Rerun on 2026-12-06: `flai touches suggest` returns the declared nine files and nothing new; the touches stand.

`after`: none. S-0028 and S-0037 change some of the same files (`scripts/test.sh`, `scripts/README.md`); the trial merge judges that, and this story reads nothing they write.

Figures, revised 2026-12-06 after the operator's edit of the cost of delay input:

- Cost of delay value 187.50 USD a week, as `flai cod` computes it from the operator's input: 1h15m of time lost per 168h cycle at 150 USD an hour, 1.00 cycle a week. It was 125 with the 50m input. I left the computed value.
- Forecast 2h, delivery 2026-12-06T21:30:00Z. flai's own run now gives 10m (median of four done remediation stories per unit of size, size 12), which is too low for a new script, its fake-docker test, three documents, and two issue closures; S-0020 changed every `buf.gen.yaml` and was forecast at 3h, and this changes one script and its test. The earlier delivery of 11:00 had passed, so I took flai's delivery of 21:30, which follows the pull order (3rd, in-progress limit 4).
- Tasks are unchanged: T-0125, then T-0128, then T-0130, then T-0132, four layers. None is split, merged, or dropped.
