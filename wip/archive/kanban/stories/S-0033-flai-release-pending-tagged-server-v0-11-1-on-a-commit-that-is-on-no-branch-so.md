---
id: S-0033
type: story
nature: remediation
title: flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran
status: done
parent: E-0004
owner: alex
created: 2026-11-06T07:49:36Z
updated: 2026-12-06T21:44:49Z
transitions:
  - to: ready
    at: 2026-12-06T08:30:52Z
    by: alex
  - to: in-progress
    at: 2026-12-06T08:30:57Z
    by: agent-S-0033
  - to: review
    at: 2026-12-06T08:55:17Z
    by: agent-S-0033
  - to: in-progress
    at: 2026-12-06T08:59:51Z
    by: flai
  - to: review
    at: 2026-12-06T09:00:14Z
    by: agent-S-0033
  - to: in-progress
    at: 2026-12-06T09:01:27Z
    by: flai
  - to: review
    at: 2026-12-06T21:43:49Z
    by: agent-S-0033
  - to: done
    at: 2026-12-06T21:44:49Z
    by: alex
blocked:
  - from: 2026-12-06T09:01:41Z
    until: 2026-12-06T21:18:07Z
    reason: awaiting the operator on TH-0042
tags: []
topics: [release, scripts]
touches: [scripts/check-release-head.sh, scripts/test-check-release-head.sh, scripts/test.sh, scripts/fetch.sh, scripts/README.md, docs/operators/release.md, design/system/release.md, design/conventions/git.md, design/workflows/formulas/publish.md, design/issues/I-0011-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md, design/issues/summary.md, design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1972
  priced_by: harness
  turns:
    - day: 2026-12-06
      work: 131
  models:
    - model: claude-sonnet-5-5
      input: 282
      output: 30708
      cache_read: 20722641
      cache_write: 348235
      cost: 3.7728
  strategic:
    - kind: planner
      seconds: 305
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 74
          output: 11313
          cache_read: 2257047
          cache_write: 190539
          cost: 0.0938
        - model: claude-sonnet-5-5
          input: 190
          output: 34974
          cache_read: 12003256
          cache_write: 475991
          cost: 5.0018
    - kind: orchestrator
      seconds: 80
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 58
          output: 429
          cache_read: 1782314
          cache_write: 296533
          cost: 1.4231
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1h
    by: flai
    at: 2026-11-06T07:49:36Z
  value: 150
  by: planner-S-0033
  at: 2026-11-29T13:36:12Z
forecast:
  duration: 20m
  delivery: 2026-11-29T14:05:00Z
  basis: "flai forecast gave 11m and 2026-11-29T13:55:00Z from a 48 s per unit of size median over 4 done remediation stories; raised to 20m because the story is four tasks with a throwaway-repository test and its close-out runs the whole of scripts/test.sh, and the delivery moved by the same 9m."
  by: planner-S-0033
  at: 2026-11-29T13:36:12Z
finalized:
  by: alex
  at: 2026-12-06T08:30:49Z
---
# S-0033 flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran

## Goal

This story remediates [I-0011](../../../design/issues/I-0011-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md), "flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0011 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0011 is closed with `flai issue close I-0011 --reason` saying what fixed it

## Tasks
- T-0110 Add scripts/check-release-head.sh with a test that reproduces I-0011
- T-0111 Run the head check from scripts/fetch.sh, the publish formula's first step
- T-0113 Document the head check in the publish runbook, release design, and conventions
- T-0114 Close I-0011 with what fixed it and what it leaves open

## Notes

Cost of delay inputs set by flai from I-0011. time_lost_per_cycle 1h: 1h per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-11-06T07:36:38Z, 0 days before this story; under one cycle counts as one).

### Planning

#### What the instance shows

- `server/v0.11.1` points at `130a92b` "chore: commit wip" (2026-11-05 18:52 -0700), made 42 seconds before the tag.
- `130a92b` heads a line of five commits that left main at `9b60c6c`. No branch holds it.
- Its tree has one workflow, `system-flow-check.yml`, and no `release-server.yml`, so the tag started nothing.
- `origin/main` was at `9b60c6c` that day (TH-0018), which the line contains. A check against `origin/main` alone would have passed.
- Not established: which checkout or branch the publish ran in.

#### Proposed solution

flai is not in this repository, so the guard is a script here: `scripts/check-release-head.sh`. It requires branch `main`, `origin/main` contained in `HEAD`, and every component's release workflow in `HEAD`. `scripts/fetch.sh` runs it, which covers the publish formula and the runbook's commands.

It does not cover a bare `flai release --pending` or the board's Publish action. E-0004 says a release tag is always on the main branch; only a change in flai (`bytepunx/system-flow`) enforces that for every way of publishing.

#### Touches

| Path | Source |
|------|--------|
| `scripts/check-release-head.sh` | layout: new, beside the other scripts |
| `scripts/test-check-release-head.sh` | layout: new, named as the other script tests are |
| `scripts/test.sh` | layout: it runs the script tests |
| `scripts/fetch.sh` | design: the publish formula's first step |
| `scripts/README.md` | co-change |
| `docs/operators/release.md` | design: the publish runbook |
| `design/system/release.md` | design: the release flow |
| `design/conventions/git.md` | design: how this project publishes, below the marker |
| `design/workflows/formulas/publish.md` | design: the formula's notes, below the marker |
| `design/issues/I-0011-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md` | criteria: closing the issue |
| `design/issues/summary.md` | criteria: `flai issue close` regenerates it |

`flai touches suggest` also listed `system-flow.yaml` and `scripts/test-client-elixir.sh`; neither is part of this change. No folder touch is kept.

#### Order

No story is in `after`: this one reads no other story's output. S-0028 also changes `scripts/test.sh`, `scripts/README.md`, and the two release documents; a trial merge judges that.

#### Figures

- Forecast 20m, delivery 2026-11-29T14:05:00Z. flai gave 11m from a median over small stories. Raised for four tasks and a close-out that runs the whole of `scripts/test.sh`. The delivery assumes the draft is finalized now.
- Cost of delay 150 USD a week, as `flai cod` gives it: 1h lost per 168h cycle at `planning.hour_rate` 150. Not adjusted. The story's own inputs are used, not E-0004's 2h.
- 2026-12-06T08:59:51Z: moved to in-progress: flai serve's kluster deploy of S-0033 failed at the deploy step, at commit 5d2bef5cfe44
- 2026-12-06T09:01:27Z: moved to in-progress: flai serve's kluster deploy of S-0033 failed at the deploy step, at commit 4111c132032e
