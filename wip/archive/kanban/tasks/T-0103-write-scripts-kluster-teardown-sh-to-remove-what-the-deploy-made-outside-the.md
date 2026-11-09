---
id: T-0103
type: task
nature: feature
title: Write scripts/kluster-teardown.sh to remove what the deploy made outside the namespace
status: done
parent: S-0035
owner: alex
created: 2026-11-08T00:08:15Z
updated: 2026-11-08T00:34:02Z
transitions:
  - to: ready
    at: 2026-11-08T00:14:17Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-08T00:14:17Z
    by: agent-S-0035
  - to: done
    at: 2026-11-08T00:34:02Z
    by: agent-S-0035
stream: S-0035
tags: [scripts, kluster]
touches: [scripts/kluster-teardown.sh, scripts/test-kluster-teardown.sh]
after: [T-0100]
usage:
  source: log
  seconds: 1185
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 3529
      cache_read: 758596
      cache_write: 15571
      cost: 0.1676
---
# T-0103 Write scripts/kluster-teardown.sh to remove what the deploy made outside the namespace

## Work

Write `scripts/kluster-teardown.sh`, the `teardown` command of the manifest's `kluster:` block. flai deletes the namespace itself after it, so this removes what lies outside the namespace. It waits for T-0100 because it sources `scripts/kluster-env.sh` for the release name.

- `cd` to the repository root; `require_tool helm` and `require_tool kubectl`; require `KUBECONFIG`.
- Run `helm uninstall "$signet_release" --namespace "$signet_namespace" --wait` when the release exists (`helm status` succeeds). Helm owns the chart's cluster-scoped ClusterRole and ClusterRoleBinding `<release>-tokenreview`, so the uninstall removes them; they would otherwise outlive the namespace. A release already gone is not an error: the script exits 0 and says so.
- After the uninstall, check with `kubectl get clusterrole,clusterrolebinding` that no object named `<release>-tokenreview` remains, and delete it with `kubectl delete --ignore-not-found` when one does (an interrupted deploy can leave one without a release).
- Never touch the default namespace's release from a story's namespace: the release name carries the namespace, so `s-0035` removes only `signet-s-0035`.
- Delete nothing in `$FLAI_KLUSTER_STATE`; flai deletes it.

Write `scripts/test-kluster-teardown.sh` with fake `helm` and `kubectl` first on `PATH`: assert the uninstall for an existing release, the exit 0 for an absent one, the removal of a leftover ClusterRole, and that the default namespace and a story namespace name different releases.

## Done when

- `scripts/kluster-teardown.sh` removes the release and its cluster-scoped objects for `$FLAI_KLUSTER_NAMESPACE`, exits 0 when they are gone already, and `scripts/test-kluster-teardown.sh` passes.
- `flai check --strict` and the markdown lint pass for the task's files.

## Notes
