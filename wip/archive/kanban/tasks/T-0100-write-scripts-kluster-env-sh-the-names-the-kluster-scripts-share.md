---
id: T-0100
type: task
nature: feature
title: Write scripts/kluster-env.sh, the names the kluster scripts share
status: done
parent: S-0035
owner: alex
created: 2026-11-08T00:07:53Z
updated: 2026-11-08T00:14:03Z
transitions:
  - to: ready
    at: 2026-11-08T00:13:23Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-08T00:13:24Z
    by: agent-S-0035
  - to: done
    at: 2026-11-08T00:14:03Z
    by: agent-S-0035
stream: S-0035
tags: [scripts, kluster]
touches: [scripts/kluster-env.sh, scripts/test-kluster-env.sh]
usage:
  source: log
  seconds: 39
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 3475
      cache_read: 746998
      cache_write: 15332
      cost: 0.165
---
# T-0100 Write scripts/kluster-env.sh, the names the kluster scripts share

## Work

Write `scripts/kluster-env.sh`, a POSIX `sh` file the build, deploy, and teardown scripts source (`. "$(dirname "$0")/kluster-env.sh"`). It sets no state of its own and runs nothing. It reads the variables flai gives a kluster job (`FLAI_KLUSTER_NAMESPACE`, `FLAI_KLUSTER_TAG`, `FLAI_KLUSTER_PREFIX`, `FLAI_KLUSTER_STATE`, `KUBECONFIG`; see `design/system/kluster.md` in system-flow) and defines, from them:

- `signet_namespace`: `FLAI_KLUSTER_NAMESPACE`, refused (exit 2 with a message) when empty.
- `signet_image`: `ghcr.io/bytepunx/signetd:${FLAI_KLUSTER_TAG}`, the chart's `image.registry`, `image.repository`, and `image.tag`, split as `signet_image_registry`, `signet_image_repository`, `signet_image_tag`.
- `signet_release`: the Helm release name. `signet` in the default namespace (the manifest's name, `signet`) and `signet-<namespace>` in any other, because the chart's ClusterRole and ClusterRoleBinding are named after the release and are cluster-scoped, so two namespaces cannot share one release name. Record this reason in a comment.
- `signet_chart`: `server/deploy/helm/signet` from the repository root, which the script's caller `cd`s to.
- `signet_secret` (`signet-secrets`, holding `SIGNET_DB_CONN_STRING` and `SIGNET_AUDIT_CHAIN_KEY`) and `signet_master_key_secret` (`signet-master-key`, field `master.key`).
- `signet_trust_domain`: `${SIGNET_KLUSTER_TRUST_DOMAIN:-dev.cluster.local}`, kluster's default trust domain.
- A `require_tool` function that exits 127 with `<tool> is required on PATH` when a tool is missing.

Write `scripts/test-kluster-env.sh` in the style of `scripts/test-ensure-client-elixir-image.sh`: source the file with different environments and assert each name, including the release name for the default namespace and for `s-0035`, and the refusal of an empty namespace.

This task runs first: the three scripts after it read these names, so a rename here is one edit.

## Done when

- `scripts/kluster-env.sh` defines every name above and `scripts/test-kluster-env.sh` passes.
- The file has a header comment saying what sources it and where each variable comes from.
- `flai check --strict` and the markdown lint pass for the task's files.

## Notes
