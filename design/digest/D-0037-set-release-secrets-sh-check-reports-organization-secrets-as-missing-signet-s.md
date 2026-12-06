---
id: D-0037
title: "set-release-secrets.sh check reports organization secrets as missing: signet's release secrets are shared from the organization, so `missing` does not mean unset"
kind: cause
sources: [S-0028, I-0019]
topics: [release, ci, github, scripts]
paths: [scripts/set-release-secrets.sh, docs/operators/release.md]
date: 2026-12-06
status: absorbed
absorbed_by: "design/system/release.md#components"
asked_again: []
cited: [S-0040]
---

# D-0037 set-release-secrets.sh check reports organization secrets as missing: signet's release secrets are shared from the organization, so `missing` does not mean unset

`scripts/set-release-secrets.sh check` calls `gh secret list --repo`, which lists only the repository's own secrets. In S-0028 it printed `missing` for all six names. `gh api repos/bytepunx/signet/actions/organization-secrets` listed `BSR_AUTH_TOKEN`, `CARGO_REGISTRY_TOKEN`, `DOCKERHUB_TOKEN`, `DOCKERHUB_USERNAME`, and `HEX_API_KEY` as organization secrets shared with the repository. `NUGET_USER` was in neither list.

Check the organization endpoint, which gives names only, before treating a secret as unset. I-0019 records the defect, and S-0040 is the story that remediates it.

Sources: S-0028 (`wip/archive/agents/S-0028.md`, Decisions), I-0019.
