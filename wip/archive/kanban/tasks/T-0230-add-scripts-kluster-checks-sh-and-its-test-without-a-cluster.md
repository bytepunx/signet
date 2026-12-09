---
id: T-0230
type: task
nature: feature
title: Add scripts/kluster-checks.sh and its test without a cluster
status: done
parent: S-0066
owner: alex
created: 2026-12-09T00:12:13Z
updated: 2026-12-09T00:14:58Z
transitions:
  - to: ready
    at: 2026-12-09T00:12:38Z
    by: agent-S-0066
  - to: in-progress
    at: 2026-12-09T00:12:38Z
    by: agent-S-0066
  - to: done
    at: 2026-12-09T00:14:58Z
    by: agent-S-0066
stream: S-0066
tags: []
touches: [scripts/kluster-checks.sh, scripts/test-kluster-checks.sh, scripts/kluster-env.sh]
usage:
  source: log
  seconds: 140
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 17
      output: 7150
      cache_read: 1684811
      cache_write: 30011
      cost: 0.3562
---
# T-0230 Add scripts/kluster-checks.sh and its test without a cluster

## Work

Write `scripts/kluster-checks.sh`, the command `system-flow.yaml` will name under `checks:`. It reads the names from `scripts/kluster-env.sh` and, with the variables flai gives a checks run (`FLAI_KLUSTER_NAMESPACE`, `KUBECONFIG`):

- runs `helm test` on the namespace's release
- builds the `signet` CLI of the checkout with the `signet` target of `server/Dockerfile`
- makes a token for the namespace's `signet-admin`, port-forwards to the admin port, and runs `signet repo list`

Each step names itself, and a failure names the step and the cause. Write `scripts/test-kluster-checks.sh` first, with fake `helm`, `kubectl`, and `docker` on `PATH`.

Waits for nothing.

## Done when

- `scripts/test-kluster-checks.sh` passes, with a passing run and a failing one for each step.
- The test fails without the script.

## Notes
