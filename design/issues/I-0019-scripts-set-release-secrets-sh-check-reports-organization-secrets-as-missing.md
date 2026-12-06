---
id: I-0019
title: scripts/set-release-secrets.sh check reports organization secrets as missing, because it lists only the repository's own secrets
class: defect
status: closed
count: 1
cost: 5m
first_reported: 2026-12-06T08:51:48Z
last_reported: 2026-12-06T08:51:48Z
updated: 2026-12-06T23:22:42Z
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
Closed 2026-12-06T23:22:42Z: S-0040: set-release-secrets.sh check reads the organization-secrets endpoint as well as the repository's list, so a secret shared from the organization is present. scripts/test-set-release-secrets.sh reproduces the fault against a fake gh. On 2026-12-06 check against bytepunx/signet reported only NUGET_USER missing, which is in neither list.
