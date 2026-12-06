---
id: D-0033
title: "The kluster release is `signet` in the default namespace and `signet-<namespace>` elsewhere, because the chart's ClusterRole and ClusterRoleBinding are cluster-scoped"
kind: decision
sources: [S-0035]
topics: [kluster, helm, scripts, server]
paths: [scripts/kluster-env.sh, scripts/kluster-deploy.sh, scripts/kluster-teardown.sh]
date: 2026-11-09
status: absorbed
absorbed_by: "docs/operators/kluster.md#names"
asked_again: []
cited: []
---

# D-0033 The kluster release is `signet` in the default namespace and `signet-<namespace>` elsewhere, because the chart's ClusterRole and ClusterRoleBinding are cluster-scoped

S-0035 named the Helm release `signet` in the default namespace and `signet-<namespace>` in any other. The chart's ClusterRole and ClusterRoleBinding are cluster-scoped and named after the release, so two namespaces sharing one release name would collide.

> The release is `signet` in the default namespace and `signet-<namespace>` elsewhere: the chart's ClusterRole and ClusterRoleBinding are cluster-scoped and named after the release.

Source: S-0035 narrative, Decisions (wip/archive/agents/S-0035.md).
