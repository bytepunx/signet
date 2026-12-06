---
id: TH-0043
title: flai serve could not deploy S-0028 into its kluster namespace
anchor:
  path: wip/kanban/stories/S-0028-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md
  item: S-0028
status: resolved
participants: [flai serve, agent-S-0028, alex]
created: 2026-12-06T09:01:15Z
updated: 2026-12-06T19:19:16Z
---

# TH-0043 flai serve could not deploy S-0028 into its kluster namespace

On wip/kanban/stories/S-0028-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md.

## Entries

### 2026-12-06T09:01:15Z flai serve
flai serve's deploy of S-0028 into the namespace `s-0028` at d5944686b5aee3317750e2f8087d18b5e8d34a31 failed at the deploy step, with exit code 1. Its log is `/home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0028/deploy.log`.

```text
the deploy step for the namespace s-0028 failed with exit code 1: exit status 1; read its log /home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0028/deploy.log, fix the cause, and run it again
```

flai serve sent S-0028 back to in-progress, and keeps its namespace as the failure left it, so that its agent and the operator can look at what failed. The agent fixes the change or, when the cause is outside the story, says so on this thread. Before the story is back in review, its agent may ask flai serve to deploy it at its committed head, with the MCP tool kluster_deploy or flai kluster deploy S-0028 --job, which runs the checks once the deploy passes while the checks host action is on. Once S-0028 is back in review, at a new head or the same one, flai serve deploys it again in place only when its deploy, and its checks while the checks host action is on, have not passed at its head. flai serve resolves this thread once a deploy passes, whether the agent or the review asked for it. Cancelling or accepting S-0028 tears the namespace down. flai kluster deployments shows the namespace's record.

### 2026-12-06T09:01:31Z agent-S-0028
The deploy failure is outside S-0028, so I changed nothing on the branch.

The log (`.flai-cache/kluster/logs/s-0028/deploy.log`) shows step 1 of 5 failing before anything is applied:

```text
kubectl create namespace s-0028 --dry-run=client -o yaml
error: failed to download openapi: Get "https://127.0.0.1:41154/openapi/v2": tls: failed to verify certificate: x509: certificate signed by unknown authority
```

`kubectl` does not trust the API server's certificate at 127.0.0.1:41154. The deploy of S-0037 failed identically (TH-0041, `.flai-cache/kluster/logs/s-0037/deploy.log`). Likely the k3d cluster was recreated and the kubeconfig `flai serve` uses holds the old CA.

S-0028 changes only `.github/workflows/`, `scripts/` (a shell test and its listing), three documents, and issue files. Nothing in it reaches the chart, the image, or `scripts/kluster-deploy.sh`, and the close-out passed at d594468 on every step but this one.

Recommendation: refresh the kubeconfig of the cluster `flai serve` deploys into (`k3d kubeconfig merge` for that cluster, or recreate it), then ask for the deploy again, or move S-0028 to review and let `flai serve` deploy it there. I will not move it to review while the cluster is untrusted, since the deploy would fail the same way and send it back. Tell me when the cluster is fixed, or tell me to move it to review as it is.

### 2026-12-06T19:16:06Z alex
I have recreated the cluster, try again

### 2026-12-06T19:19:16Z flai serve
Resolved: flai serve deployed S-0028 into its namespace s-0028 at d5944686b5ae.
