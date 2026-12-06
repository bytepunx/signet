---
id: S-0028
type: story
nature: remediation
title: ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit
status: done
parent: E-0004
owner: arobson
created: 2026-11-05T20:45:12Z
updated: 2026-12-06T21:16:16Z
transitions:
  - to: ready
    at: 2026-12-06T08:30:45Z
    by: alex
  - to: in-progress
    at: 2026-12-06T08:30:49Z
    by: agent-S-0028
  - to: review
    at: 2026-12-06T09:00:54Z
    by: agent-S-0028
  - to: in-progress
    at: 2026-12-06T09:01:15Z
    by: flai
  - to: review
    at: 2026-12-06T19:19:20Z
    by: agent-S-0028
  - to: done
    at: 2026-12-06T21:16:16Z
    by: alex
blocked:
  - from: 2026-12-06T09:01:37Z
    until: 2026-12-06T19:16:07Z
    reason: awaiting the operator on TH-0043
tags: []
topics: [ci, release]
touches: [scripts/test-workflow-secrets.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", ".github/workflows/release-client-rust.yml", proto/README.md, docs/operators/release.md, design/system/release.md, design/issues/I-0006-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md, design/issues/summary.md, design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 2093
  priced_by: harness
  turns:
    - day: 2026-12-06
      ceremony: 5
      hand_edits: 1
      work: 119
  models:
    - model: claude-sonnet-5-5
      input: 272
      output: 34461
      cache_read: 16551373
      cache_write: 417351
      cost: 3.6697
  strategic:
    - kind: orchestrator
      seconds: 107
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 77
          output: 599
          cache_read: 1966815
          cache_write: 458536
          cost: 1.7068
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-11-05T20:45:12Z
  value: 25
  by: planner-S-0028
  at: 2026-11-29T13:36:01Z
forecast:
  duration: 20m
  delivery: 2026-11-29T14:05:00Z
  basis: "flai gave 10m (48 s per unit over 4 done remediation stories, size 12); doubled for a new shell test with a fixture, four tasks, and a close-out that the BSR rate limit has stopped before (I-0007)."
  by: planner-S-0028
  at: 2026-11-29T13:34:06Z
finalized:
  by: alex
  at: 2026-12-06T08:30:42Z
---
# S-0028 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit

## Goal

This story remediates [I-0006](../../../design/issues/I-0006-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md), "ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0006 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0006 is closed with `flai issue close I-0006 --reason` saying what fixed it

## Tasks
- T-0106 Test that every secret a workflow reads is one set-release-secrets.sh manages
- T-0107 Pass BSR_AUTH_TOKEN to the buf runs of release-client-rust.yml
- T-0108 Name BSR_AUTH_TOKEN wherever the docs say how BSR calls authenticate
- T-0109 Check the BSR secret is set and close I-0006

## Notes

Cost of delay inputs set by flai from I-0006. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-10-29T17:59:55Z, 7.1 days before this story).

### Planning

Written by planner-S-0028 on 2026-11-29. Plan, accepted by the operator with T-0107 kept: TH-0028.

Proposed solution, from the issue's one instance (S-0009): commit `970e598`, on `origin/main`, already renamed the secret to `BSR_AUTH_TOKEN` in the workflows. This story adds the test that keeps it so, gives `release-client-rust.yml` the token it never passed, corrects the documents left behind, and closes the issue. Digest D-0021 records the secret's name.

Epic: the operator put the story under E-0004 after the tasks were written. E-0004 is done only when "CI and the release workflows authenticate to the BSR with the secret the repository holds", which T-0107 is needed for. This story's cause (a wrong or missing secret in a workflow) is not that of S-0023, whose instances (with those of S-0027, merged into it) are local test runs with no `BUF_TOKEN` in the environment.

The story declared no touches. No folder touch is kept.

| Touch | Source |
|-------|--------|
| `scripts/test-workflow-secrets.sh` (new) | layout: the test of criterion 1, beside the other `test-*.sh` |
| `scripts/test.sh`, `scripts/README.md` | layout: where a script test is run and listed |
| `.github/workflows/system-flow-check.yml` | layout: its `check` job is required on `main` and is not path-filtered |
| `.github/workflows/release-client-rust.yml` | layout: its `buf` runs pass no token |
| `proto/README.md` | layout: still names the secret `BUF_TOKEN` |
| `docs/operators/release.md` | layout: the checklist lists only some workflows that read the secret |
| `design/system/release.md` | design: Release and CI, Components |
| `design/issues/I-0006-...md`, `design/issues/summary.md` | criterion 2: `flai issue close` writes them |

`flai touches suggest` listed by co-change only other issue files, `system-flow.yaml`, role definitions, and Elixir client files, none of which the criteria reach, so none was taken.

Forecast: 20m, delivery 2026-11-29T14:05:00Z. flai gave 10m from a 48 s per unit median. Doubled for a new shell test with a fixture, four tasks, and a close-out that the BSR rate limit has stopped before (I-0007). The delivery moves with it; flai places the story behind the other drafts in the pull order, so the date holds only if they are finalized and worked at their forecast pace.

Cost of delay: 25 USD a week, as `flai cod` gives it, unadjusted: 10m of time lost per 168h cycle at 150 USD an hour (`planning.hour_rate`, set by the operator on TH-0028). The story has its own input, so E-0004's does not apply to it. The input rests on one occurrence from before `970e598`, so the loss left now is likely smaller; it is the operator's, and stands.

After: none. S-0023 concerns the same rate limit in local runs, and this story reads nothing it writes.
- 2026-12-06T09:01:15Z: moved to in-progress: flai serve's kluster deploy of S-0028 failed at the deploy step, at commit d5944686b5ae
