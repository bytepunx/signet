---
id: T-0206
type: task
nature: remediation
title: Stop the kluster deploy before step 1 with the cause and the remedy when kubectl does not trust the API certificate
status: done
parent: S-0053
owner: alex
created: 2026-12-07T23:55:06Z
updated: 2026-12-08T03:53:53Z
transitions:
  - to: ready
    at: 2026-12-08T03:52:37Z
    by: agent-S-0053
  - to: in-progress
    at: 2026-12-08T03:52:37Z
    by: agent-S-0053
  - to: done
    at: 2026-12-08T03:53:53Z
    by: agent-S-0053
stream: S-0053
tags: [scripts, kluster, docs]
touches: [scripts/kluster-deploy.sh, scripts/test-kluster-deploy.sh, docs/operators/kluster.md, scripts/README.md]
usage:
  source: log
  seconds: 76
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 2859
      cache_read: 848801
      cache_write: 30071
      cost: 0.2314
---
# T-0206 Stop the kluster deploy before step 1 with the cause and the remedy when kubectl does not trust the API certificate

## Work

First task: it waits for none.

I-0020 and D-0036 give the instances. `kubectl` did not trust the API server's certificate, so `scripts/kluster-deploy.sh` failed at step 1/5 with an openapi download error that names neither the cause nor a remedy. The kubeconfig is flai's, so the script does not read, replace, or fetch one.

1. In `scripts/test-kluster-deploy.sh`, reproduce the failure: make the fake `kubectl` fail with `x509: certificate signed by unknown authority`, and see the new assertions fail.
2. In `scripts/kluster-deploy.sh`, before step 1 and outside `--dry-run`, ask the API server for its version (`kubectl get --raw /version`). On a failure, print `kubectl`'s own error and exit non-zero before anything is applied. When the error is the unknown authority, also say that the kubeconfig flai gave does not match the cluster, that the change being deployed is not the cause, and that the operator runs `flai kluster up` on the host, which writes the kubeconfig again for a running cluster.
3. In `docs/operators/kluster.md`, add the runbook for this failure: the error text, `flai kluster up` first, what to do for a stopped cluster, and `flai kluster down` then `flai kluster up` as the last resort, which destroys the cluster's data. Add the check to the Deploy section and bump `updated`.

## Done when

- A test in `scripts/test-kluster-deploy.sh` reproduces the unknown authority error and asserts the exit code, the cause and remedy in the output, and that no `apply`, secret, or `helm` call follows
- A test asserts that another API failure prints `kubectl`'s error without the unknown authority advice
- The assertions that passed before still pass, `--dry-run` included
- `docs/operators/kluster.md` holds the runbook
- `flai test` on the three paths passes

## Notes
