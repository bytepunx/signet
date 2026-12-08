---
id: S-0054
type: story
nature: improvement
title: The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace
status: done
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-08T03:11:13Z
transitions:
  - to: ready
    at: 2026-12-08T02:45:23Z
    by: alex
  - to: in-progress
    at: 2026-12-08T02:45:34Z
    by: agent-S-0054
  - to: review
    at: 2026-12-08T03:00:03Z
    by: agent-S-0054
  - to: done
    at: 2026-12-08T03:11:13Z
    by: alex
tags: [kluster]
topics: [kluster, deployment, testing]
touches: [scripts/kluster-deploy.sh, scripts/test-kluster-deploy.sh, docs/operators/kluster.md, scripts/README.md, design/issues/I-0021-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md, design/issues/summary.md, design/issues/I-0043-a-kluster-deploy-of-signet-runs-the-host-s-golden-path-check-whose-script.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 876
  priced_by: harness
  turns:
    - day: 2026-12-08
      hand_edits: 3
      work: 134
  models:
    - model: claude-sonnet-5-5
      input: 302
      output: 40635
      cache_read: 27272562
      cache_write: 286360
      cost: 4.2198
  strategic:
    - kind: orchestrator
      seconds: 92
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 19
          output: 246
          cache_read: 537441
          cache_write: 136626
          cost: 0.43
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-12-07T23:52:33Z
  value: 25
  by: planner-S-0054
  at: 2026-12-07T23:55:08Z
forecast:
  duration: 20m
  delivery: 2026-12-08T00:25:00Z
  basis: "Adjusted from flai's 8m: size does not count the image build, the namespace deploy, and the live admin commands; S-0024 and S-0034 took about 21m each."
  by: planner-S-0054
  at: 2026-12-07T23:55:08Z
finalized:
  by: alex
  at: 2026-12-08T02:45:19Z
---
# S-0054 The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace

## Goal

This story remediates [I-0021](../../../design/issues/I-0021-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md), "The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0021 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0021 is closed with `flai issue close I-0021 --reason` saying what fixed it

## Tasks
- T-0187 Grant signet-admin admin access in the kluster deploy, with its test and operator docs
- T-0190 Try an admin command against the story's kluster namespace
- T-0192 Close I-0021, saying what fixed it

## Notes

Cost of delay inputs set by flai from I-0021. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T21:55:52Z, 1.1 days before this story; under one cycle counts as one).

### Kluster verification

The deploy of `s-0054` passed at `86c45b68f8f6`, and the admin commands in T-0190's notes gave the same outcomes there. The same job's checks step failed: this host's `golden-path` check names a script signet does not have, so no check of this story ran (I-0043). The branch was then rebased onto main, which brought S-0057's Rust client, and gained the commit recording I-0043. Neither changes anything the deploy builds, so it was not deployed again.

### Planning

**Proposed solution.** `scripts/kluster-deploy.sh` sets `signet.adminSubjects` to `serviceaccount:<namespace>:signet-admin`, in every namespace it deploys into, the default `signet` one included. The chart already creates that ServiceAccount and renders the value into `SIGNET_ADMIN_SUBJECTS`, so neither the chart nor the server changes. A ClusterRoleBinding on `signet.io/adminoperations` is not proposed: it is cluster-scoped, so it would give one namespace's account admin on every namespace's signet, and teardown would have to remove it.

**Touches.** None was declared. No folder touch is kept.

| Touch | Source |
|-------|--------|
| `scripts/kluster-deploy.sh` | design: I-0021 and D-0039 name it |
| `scripts/test-kluster-deploy.sh` | layout: the script's test, for the first criterion |
| `docs/operators/kluster.md` | design: D-0039 names it; it describes the deploy's values |
| `scripts/README.md` | co-change: 1 of the 2 commits on the seeds; it describes the script |
| `design/issues/I-0021-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md` | design: the second criterion closes it |
| `design/issues/summary.md` | layout: closing an issue rewrites it |

`docs/operators/index.md` also changed once with the seeds and is left out: nothing in this change reaches the index.

**After.** None. The story reads no other story's output. S-0053 is about a deploy that failed on the cluster's certificate; S-0037 deployed successfully after that failure, so this story does not wait for it.

**Forecast: 20m, adjusted from flai's 8m.** flai scales a median of 58 s per unit of size. This story also builds the image, deploys a namespace with CockroachDB and unseal, builds the CLI, and runs admin commands through a port-forward (T-0190), which size does not count. The done improvement stories S-0024 and S-0034 took about 21m each. Delivery moves 12m later than flai's 2026-12-08T00:13Z to match, and assumes the draft is finalized and pulled in turn.

**Cost of delay: 25.00 USD a week, as flai works it out.** 10m lost per 168h cycle at 150 USD an hour. It rests on one occurrence, and no reason was found to change it.
