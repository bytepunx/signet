---
id: I-0020
title: "flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)"
class: blocker
status: open
count: 1
cost: 10m
first_reported: 2026-12-06T09:00:07Z
last_reported: 2026-12-06T09:00:07Z
updated: 2026-12-07T23:52:33Z
---

# I-0020 flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)

## Description
flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority)

## Instances

### 2026-12-06T09:00:07Z
Story: S-0033.
S-0033: flai serve's deploy of s-0033 at 5d2bef5 failed at step 1/5 of scripts/kluster-deploy.sh. `kubectl create namespace s-0033 --dry-run=client -o yaml` could not download the openapi document from `https://127.0.0.1:41154`: tls: failed to verify certificate: x509: certificate signed by unknown authority. The cause is the host's kubeconfig or the cluster's CA, not the story: S-0033 changes no deploy script, chart, or manifest (it adds scripts/check-release-head.sh and edits scripts/fetch.sh, scripts/test.sh, and docs). Log: .flai-cache/kluster/logs/s-0033/deploy.log. Needs the operator: refresh the cluster's CA or kubeconfig.

## Remediation

Story S-0053 remediates this issue, created from it at 2026-12-07T23:52:33Z.
