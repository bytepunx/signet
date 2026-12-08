---
id: S-0053
type: story
nature: remediation
title: "flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)"
status: backlog
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-08T03:47:41Z
transitions: []
tags: []
topics: [kluster, deployment, testing]
touches: [scripts/kluster-deploy.sh, scripts/test-kluster-deploy.sh, docs/operators/kluster.md, design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md, design/issues/summary.md]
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
      seconds: 773
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 302
          output: 19977
          cache_read: 28081143
          cache_write: 106457
          cost: 3.4343
    - kind: orchestrator
      seconds: 20
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 11
          output: 82
          cache_read: 257936
          cache_write: 65796
          cost: 0.2083
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-12-07T23:52:33Z
  value: 25
  by: planner-S-0053
  at: 2026-12-07T23:55:34Z
forecast:
  duration: 19m
  delivery: 2026-12-08T04:16:00Z
  basis: "Its own forecast of 19m; 2nd in the pull order with an in-progress limit of 4, behind S-0052."
  by: flai
  at: 2026-12-08T03:46:28Z
finalized:
  by: alex
  at: 2026-12-08T03:47:41Z
---
# S-0053 flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)

## Goal

This story remediates [I-0020](../../../design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md), "flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0020 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0020 is closed with `flai issue close I-0020 --reason` saying what fixed it

## Tasks
- T-0206 Stop the kluster deploy before step 1 with the cause and the remedy when kubectl does not trust the API certificate
- T-0209 Prove the check against the running cluster and close I-0020

## Notes

Cost of delay inputs set by flai from I-0020. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-06T09:00:07Z, 1.6 days before this story; under one cycle counts as one).

### Planning

#### Proposed solution

What is known, from I-0020, D-0036, and TH-0043:

- `kubectl` did not trust the API server's certificate, so the deploy failed at step 1/5. The same happened to the deploys of S-0028, S-0033, S-0036, and S-0037.
- The change being deployed was not the cause. The operator recreated the cluster, and S-0028 then deployed at the same commit.
- The kubeconfig is flai's. `flai kluster up --help` says that for a running cluster it writes the kubeconfig again, which is how a stale one is refreshed.

Not verified: why the certificate stopped matching. A stale kubeconfig is the likely reason.

Proposal: this repository cannot keep flai's kubeconfig current, so the deploy script stops before step 1 with the cause and the remedy, and the operator guide gets the runbook (T-0206). Rejected: the script fetching a kubeconfig of its own, because flai's kubeconfig for the cluster is kept from agents' work (ADR-0292 in system-flow). Criterion 1 as written asks for more than this: see the plan's thread on S-0053.

#### Touches

| Touch | Source |
|-------|--------|
| `scripts/kluster-deploy.sh` | layout: the script I-0020 names as failing; `flai touches suggest` was seeded with it and listed no co-change |
| `scripts/test-kluster-deploy.sh` | layout: that script's test, for criterion 1 |
| `docs/operators/kluster.md` | design: the operator guide for the deploy; D-0036 names it |
| `design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md` | criteria: criterion 2 closes it |
| `design/issues/summary.md` | layout: `flai issue close` rewrites it |

No folder touch is kept. No `after`: the story reads no other story's output. S-0052 and S-0054 also touch `docs/operators/kluster.md`, and S-0054 the deploy script and its test; a trial merge judges that.

#### Forecast

19m stands, as `flai forecast` gave it after the touches were written (4m before, with none). The code change is small, and the real deploy in T-0209 accounts for part of the time. The delivery assumes the draft is finalized at once.

#### Cost of delay

25 USD a week stands, as `flai cod` gave it: 10m a week at 150 USD an hour. The input counts one occurrence, while D-0036 shows four deploys failing the same way. The input is left as flai set it.
