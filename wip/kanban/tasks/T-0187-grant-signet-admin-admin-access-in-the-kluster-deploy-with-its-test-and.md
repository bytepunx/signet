---
id: T-0187
type: task
nature: improvement
title: Grant signet-admin admin access in the kluster deploy, with its test and operator docs
status: done
parent: S-0054
owner: alex
created: 2026-12-07T23:54:42Z
updated: 2026-12-08T02:48:53Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:06Z
    by: agent-S-0054
  - to: in-progress
    at: 2026-12-08T02:46:06Z
    by: agent-S-0054
  - to: done
    at: 2026-12-08T02:48:53Z
    by: agent-S-0054
stream: S-0054
tags: [kluster]
touches: [scripts/kluster-deploy.sh, scripts/test-kluster-deploy.sh, docs/operators/kluster.md, scripts/README.md]
usage:
  source: log
  seconds: 167
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 17
      output: 2239
      cache_read: 1502693
      cache_write: 15778
      cost: 0.2325
---
# T-0187 Grant signet-admin admin access in the kluster deploy, with its test and operator docs

## Work

Change the test first, so that it reproduces I-0021 by failing. In `scripts/test-kluster-deploy.sh`:

- Expect `--set signet.adminSubjects=serviceaccount:<namespace>:signet-admin` in the `helm upgrade` and `helm template` calls, for `s-0035` and for the default namespace.
- In the real render, expect the ConfigMap's `SIGNET_ADMIN_SUBJECTS` to name that subject, and the admin ServiceAccount to be `signet-admin`.

Then add the value to `scripts/kluster-deploy.sh` and its header comment. Use the chart's allowlist, not a ClusterRoleBinding: a binding is cluster-scoped, so it would grant one namespace's account admin on every namespace's signet, and teardown would have to remove it.

In `docs/operators/kluster.md`, say that the deploy grants the namespace's `signet-admin` and nobody else, that this differs from kluster's own signet addon values, and how to try an admin command: a token with audience `signet`, a port-forward to the admin port 8444, and `signet repo list`. Never write a token's value. Update the `kluster-deploy.sh` row in `scripts/README.md`.

## Done when

- `scripts/test-kluster-deploy.sh` failed before the script change and passes after it, the chart render included.
- `docs/operators/kluster.md` and `scripts/README.md` describe the grant.

## Notes
