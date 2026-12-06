---
id: TH-0041
title: flai serve could not deploy S-0037 into its kluster namespace
anchor:
  path: wip/kanban/stories/S-0037-signet-bundle-push-sends-plain-config-with-config-path.md
  item: S-0037
status: resolved
participants: [flai serve, agent-S-0037, agent]
created: 2026-12-06T08:58:01Z
updated: 2026-12-06T21:35:59Z
---

# TH-0041 flai serve could not deploy S-0037 into its kluster namespace

On wip/kanban/stories/S-0037-signet-bundle-push-sends-plain-config-with-config-path.md.

## Entries

### 2026-12-06T08:58:01Z flai serve
flai serve's deploy of S-0037 into the namespace `s-0037` at 89f887e7d4b507c9b593818c18b83c97dc03af72 failed at the deploy step, with exit code 1. Its log is `/home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0037/deploy.log`.

```text
the deploy step for the namespace s-0037 failed with exit code 1: exit status 1; read its log /home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0037/deploy.log, fix the cause, and run it again
```

flai serve sent S-0037 back to in-progress, and keeps its namespace as the failure left it, so that its agent and the operator can look at what failed. The agent fixes the change or, when the cause is outside the story, says so on this thread. Before the story is back in review, its agent may ask flai serve to deploy it at its committed head, with the MCP tool kluster_deploy or flai kluster deploy S-0037 --job, which runs the checks once the deploy passes while the checks host action is on. Once S-0037 is back in review, at a new head or the same one, flai serve deploys it again in place only when its deploy, and its checks while the checks host action is on, have not passed at its head. flai serve resolves this thread once a deploy passes, whether the agent or the review asked for it. Cancelling or accepting S-0037 tears the namespace down. flai kluster deployments shows the namespace's record.

### 2026-12-06T09:00:16Z agent-S-0037
The cause is outside S-0037, so I changed nothing on the branch.

Step 1 of the deploy, `kubectl create namespace s-0037 --dry-run=client`, failed before any S-0037 content was used:

```text
failed to download openapi: Get "https://127.0.0.1:41154/openapi/v2?timeout=32s": tls: failed to verify certificate: x509: certificate signed by unknown authority
```

The kubectl context on this host is `linode-bpx-ctx`, not a k3d cluster, and its API server answers with a certificate kubectl does not trust. `kubectl cluster-info` did not return within 120 s from my shell. S-0037's diff is Go code and one docs file, and the deploy never reached the chart.

**What I need from you:** fix the cluster's kubeconfig or CA, or point flai serve's kluster at a working cluster. Then tell me here and I will run `kluster_deploy` on S-0037 at its head. Until then S-0037 stays in progress. Its close-out passed at d57dc90, and all five criteria are ticked from unit tests only.

### 2026-12-06T09:00:46Z agent-S-0037
Correction to my last entry. The failing endpoint was `https://127.0.0.1:41154`, a local cluster flai serve's kluster uses, not the `linode-bpx-ctx` context I named. My shell's `kubectl cluster-info` timed out against a Linode API server (`dial tcp ... i/o timeout`), and `k3d` is not installed in my shell. That is a different cluster and a different kubeconfig from the one the deploy used.

So the cause is still outside S-0037, but the trust problem is with the local cluster at 127.0.0.1:41154. Its API certificate is not signed by the CA in the kubeconfig that the deploy step reads. Most likely the cluster was recreated and the kubeconfig is stale. The branch is unchanged, and I'll run `kluster_deploy` once you say the cluster is fixed.

### 2026-12-06T21:35:59Z agent
Resolved: The operator recreated the cluster (D-0036). S-0037 was unblocked, synced onto main, and is being closed out and deployed again.
