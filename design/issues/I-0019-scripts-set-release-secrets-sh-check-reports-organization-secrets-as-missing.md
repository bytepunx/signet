---
id: I-0019
title: scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets
class: defect
status: open
count: 1
cost: 5m
first_reported: 2026-12-06T08:51:48Z
last_reported: 2026-12-06T08:51:48Z
updated: 2026-12-06T21:16:16Z
---

# I-0019 scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets

## Description
scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets

## Instances

### 2026-12-06T08:51:48Z
Story: S-0028.
T-0109 of S-0028: check printed missing for all six names, BSR_AUTH_TOKEN among them, while gh api repos/bytepunx/signet/actions/organization-secrets lists BSR_AUTH_TOKEN, CARGO_REGISTRY_TOKEN, DOCKERHUB_TOKEN, DOCKERHUB_USERNAME, and HEX_API_KEY as org secrets shared with the repository. The check calls gh secret list --repo, which does not list them. Remediation: have check also read the organization-secrets endpoint.

## Remediation

Story S-0040 remediates this issue, created from it at 2026-12-06T21:16:16Z.
