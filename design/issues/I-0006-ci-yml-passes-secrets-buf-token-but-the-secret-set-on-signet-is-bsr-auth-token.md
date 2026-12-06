---
id: I-0006
title: ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit
class: defect
status: closed
count: 1
cost: 10m
first_reported: 2026-10-29T17:59:55Z
last_reported: 2026-10-29T17:59:55Z
updated: 2026-12-06T08:51:50Z
---

# I-0006 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit

## Description
ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit

## Instances

### 2026-10-29T17:59:55Z
Story: S-0009.
First occurrence.

## Remediation

Story S-0028 remediates this issue, created from it at 2026-11-05T20:45:12Z.
Closed 2026-12-06T08:51:50Z: Fixed. Commit 970e598 renamed the secret to BSR_AUTH_TOKEN in ci.yml, both proto publish workflows, set-release-secrets.sh, and the release documents. S-0028 added scripts/test-workflow-secrets.sh, run by test.sh and the required check job, which fails when a workflow reads a secret that set-release-secrets.sh does not manage (it fails on a fixture reading secrets.BUF_TOKEN); passed BSR_AUTH_TOKEN as BUF_TOKEN to the two buf runs of release-client-rust.yml, which passed none; and corrected proto/README.md, the operator checklist, and the release design. BSR_AUTH_TOKEN is set as an organization secret shared with bytepunx/signet.
