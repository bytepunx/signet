---
id: S-0066
type: story
nature: improvement
title: Nothing checks a story's kluster namespace before acceptance, because signet's manifest names no checks
status: done
owner: alex
created: 2026-12-09T00:10:44Z
updated: 2026-12-09T00:36:15Z
transitions:
  - to: ready
    at: 2026-12-09T00:10:46Z
    by: alex
  - to: in-progress
    at: 2026-12-09T00:10:55Z
    by: agent-S-0066
  - to: review
    at: 2026-12-09T00:32:56Z
    by: agent-S-0066
  - to: done
    at: 2026-12-09T00:36:15Z
    by: alex
tags: []
topics: [kluster, deployment, testing, scripts]
touches: [system-flow.yaml, scripts/kluster-checks.sh, scripts/test-kluster-checks.sh, scripts/README.md, docs/operators/kluster.md, scripts/kluster-env.sh, scripts/test.sh, docs/operators/index.md, design/issues/I-0050-the-chart-s-helm-test-succeeds-when-signet-s-workload-port-cannot-be-reached.md, design/issues/summary.md, scripts/check-server-chart.sh, server/deploy/helm/signet/templates/tests/test-connection.yaml]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1326
  priced_by: harness
  turns:
    - day: 2026-12-09
      hand_edits: 1
      work: 71
  models:
    - model: claude-sonnet-5-5
      input: 170
      output: 71468
      cache_read: 16840792
      cache_write: 299981
      cost: 3.5604
  strategic:
    - kind: orchestrator
      seconds: 29
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 19
          output: 125
          cache_read: 432309
          cache_write: 108698
          cost: 0.3505
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: alex
    at: 2026-12-09T00:10:44Z
---
# S-0066 Nothing checks a story's kluster namespace before acceptance, because signet's manifest names no checks

## Goal

When flai serve deploys a story into its kluster namespace, it also runs checks against that deploy, named in signet's own `system-flow.yaml` `checks:`. A story is accepted only when signet in its namespace answers, not just when the Helm release installed.

## Acceptance criteria
- [x] `system-flow.yaml` names, under `checks:`, a script that runs the chart's Helm test (`templates/tests/test-connection.yaml`) on the story's release in its namespace, taking the namespace and kubeconfig from the variables flai gives a checks run.
- [x] The checks also make one `signet-admin` call against the namespace's signet (the admin permission S-0054 granted) and fail if it is refused or unreachable.
- [x] A check that fails names the step and the cause in its log, and a test reproduces a pass and a failure without a cluster.
- [x] `docs/operators/kluster.md` says what the checks run and how to run them by hand.

## Tasks
- T-0230 Add scripts/kluster-checks.sh and its test without a cluster
- T-0231 Name the checks in system-flow.yaml and give their test a tier
- T-0232 Document what the kluster checks run and how to run them by hand
- T-0233 Run the checks against S-0066's deployed namespace
- T-0234 Make the chart's Helm test fail when the workload port cannot be reached

## Notes

Asked for by the operator on 2026-12-08. Until now the operator ran `helm test signet-s-00NN -n s-00NN` by hand before accepting each story (with `KUBECONFIG=.flai-cache/kluster/kubeconfig`); that passed for S-0054 to S-0060.

The host-wide checks list, which held authstar's `golden-path` and stopped any project's manifest `checks:` from applying, is gone: since the flai upgrade, authstar keeps `golden-path` as its own host checks. signet's checks host action is off. Once this story is accepted, the operator turns it on with `flai serve enable checks`.

Find out from flai's kluster design which variables a checks run gets (`FLAI_KLUSTER_NAMESPACE`, `KUBECONFIG`) before relying on them; `scripts/kluster-env.sh` already reads the first.

The Helm test could not fail until this story. Its pod ran `nc` and then `echo` with no `set -e`, so it exited 0 whatever the port did. The passes for S-0054 to S-0060 showed only that the pod ran. T-0234 fixed it (I-0050), so this story also changes the chart, and the next publish patches `server`.

Verified on 2026-12-09 in namespace `s-0066`, with `flai kluster exec`, so with the namespace's own kubeconfig:

- the checks passed at `2ae2a13`
- they failed at step 1 with the Service pointed at no pod
- they failed at step 5 with `signet-admin` left off the allowlist
- an unreachable admin port was reproduced only in the test, with fakes

Not verified, because the `checks` action is off and flai takes the list from `main`:

- flai serve running the check itself, with the whole cluster's kubeconfig
- the by-hand command for the default namespace, which uses that kubeconfig and is the operator's

After acceptance and `flai serve enable checks`, a story branch that has not taken in this change fails the check until `flai stream sync` brings the script in.
