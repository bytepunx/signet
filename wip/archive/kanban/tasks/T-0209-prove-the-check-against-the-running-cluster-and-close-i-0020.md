---
id: T-0209
type: task
nature: remediation
title: Prove the check against the running cluster and close I-0020
status: done
parent: S-0053
owner: alex
created: 2026-12-07T23:55:10Z
updated: 2026-12-08T04:00:58Z
transitions:
  - to: ready
    at: 2026-12-08T03:54:10Z
    by: agent-S-0053
  - to: in-progress
    at: 2026-12-08T03:54:10Z
    by: agent-S-0053
  - to: done
    at: 2026-12-08T04:00:58Z
    by: agent-S-0053
stream: S-0053
tags: [kluster]
touches: [design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md, design/issues/summary.md]
after: [T-0206]
usage:
  source: log
  seconds: 408
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 65
      output: 16504
      cache_read: 4900339
      cache_write: 173605
      cost: 1.3358
---
# T-0209 Prove the check against the running cluster and close I-0020

## Work

Waits for T-0206: it deploys that task's script, and the closing reason says what it changed.

1. Ask flai serve to deploy the story at its committed head with the MCP tool `kluster_deploy`, so that the new check runs against the real cluster with the kubeconfig flai gives a story's deploy. The fake `kubectl` cannot show that this kubeconfig may read `/version`.
2. Close the issue with `flai issue close I-0020 --reason`. The reason says what was fixed in this repository, and what was not: flai does not write its kubeconfig again before a job, which is system-flow's to change.

## Done when

- The deploy passes at the head that holds T-0206's change, or the story's Notes say why it could not be run
- I-0020 is closed, and its reason names both what was fixed and what was left to flai

## Notes
