---
id: S-0066
type: story
nature: improvement
title: Nothing checks a story's kluster namespace before acceptance, because signet's manifest names no checks
status: in-progress
owner: alex
created: 2026-12-09T00:10:44Z
updated: 2026-12-09T00:16:27Z
transitions:
  - to: ready
    at: 2026-12-09T00:10:46Z
    by: alex
  - to: in-progress
    at: 2026-12-09T00:10:55Z
    by: agent-S-0066
tags: []
topics: [kluster, deployment, testing, scripts]
touches: [system-flow.yaml, scripts/kluster-checks.sh, scripts/test-kluster-checks.sh, scripts/README.md, docs/operators/kluster.md, scripts/kluster-env.sh, scripts/test.sh, docs/operators/index.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 332
  estimated: true
  priced_by: estimate
  turns:
    - day: 2026-12-09
      work: 29
  models:
    - model: claude-sonnet-5-5
      input: 80
      output: 326
      cache_read: 5499504
      cache_write: 235087
      cost: 1.6292
  strategic:
    - kind: orchestrator
      seconds: 4
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 3
          output: 16
          cache_read: 75057
          cache_write: 22664
          cost: 0.0631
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
- [ ] `system-flow.yaml` names, under `checks:`, a script that runs the chart's Helm test (`templates/tests/test-connection.yaml`) on the story's release in its namespace, taking the namespace and kubeconfig from the variables flai gives a checks run.
- [ ] The checks also make one `signet-admin` call against the namespace's signet (the admin permission S-0054 granted) and fail if it is refused or unreachable.
- [ ] A check that fails names the step and the cause in its log, and a test reproduces a pass and a failure without a cluster.
- [ ] `docs/operators/kluster.md` says what the checks run and how to run them by hand.

## Tasks
- T-0230 Add scripts/kluster-checks.sh and its test without a cluster
- T-0231 Name the checks in system-flow.yaml and give their test a tier
- T-0232 Document what the kluster checks run and how to run them by hand
- T-0233 Run the checks against S-0066's deployed namespace

## Notes

Asked for by the operator on 2026-12-08. Until now the operator ran `helm test signet-s-00NN -n s-00NN` by hand before accepting each story (with `KUBECONFIG=.flai-cache/kluster/kubeconfig`); that passed for S-0054 to S-0060.

The host-wide checks list, which held authstar's `golden-path` and stopped any project's manifest `checks:` from applying, is gone: since the flai upgrade, authstar keeps `golden-path` as its own host checks. signet's checks host action is off. Once this story is accepted, the operator turns it on with `flai serve enable checks`.

Find out from flai's kluster design which variables a checks run gets (`FLAI_KLUSTER_NAMESPACE`, `KUBECONFIG`) before relying on them; `scripts/kluster-env.sh` already reads the first.
