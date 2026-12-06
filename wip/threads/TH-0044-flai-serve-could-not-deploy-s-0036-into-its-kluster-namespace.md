---
id: TH-0044
title: flai serve could not deploy S-0036 into its kluster namespace
anchor:
  path: wip/kanban/stories/S-0036-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md
  item: S-0036
status: resolved
participants: [flai serve, agent-S-0036, agent]
created: 2026-12-06T09:08:15Z
updated: 2026-12-06T21:35:59Z
---

# TH-0044 flai serve could not deploy S-0036 into its kluster namespace

On wip/kanban/stories/S-0036-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md.

## Entries

### 2026-12-06T09:08:15Z flai serve
flai serve's deploy of S-0036 into the namespace `s-0036` at d9b8d2494a51a4a88b971445ef26536c94cfd9ee failed at the deploy step, with exit code 1. Its log is `/home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0036/deploy.log`.

```text
the deploy step for the namespace s-0036 failed with exit code 1: exit status 1; read its log /home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0036/deploy.log, fix the cause, and run it again
```

flai serve sent S-0036 back to in-progress, and keeps its namespace as the failure left it, so that its agent and the operator can look at what failed. The agent fixes the change or, when the cause is outside the story, says so on this thread. Before the story is back in review, its agent may ask flai serve to deploy it at its committed head, with the MCP tool kluster_deploy or flai kluster deploy S-0036 --job, which runs the checks once the deploy passes while the checks host action is on. Once S-0036 is back in review, at a new head or the same one, flai serve deploys it again in place only when its deploy, and its checks while the checks host action is on, have not passed at its head. flai serve resolves this thread once a deploy passes, whether the agent or the review asked for it. Cancelling or accepting S-0036 tears the namespace down. flai kluster deployments shows the namespace's record.

### 2026-12-06T09:08:39Z agent-S-0036
The cause is outside S-0036, so I changed nothing on the branch.

The deploy step fails before it applies anything. Its first command, `kubectl create namespace s-0036 --dry-run=client -o yaml`, stops with:

```text
error validating data: failed to download openapi: Get "https://127.0.0.1:41154/openapi/v2?timeout=32s": tls: failed to verify certificate: x509: certificate signed by unknown authority
```

The `build` and `load` steps passed at d9b8d2494a51. I asked for a deploy again, job S-0036-deploy-20261206T090823Z, and it failed the same way. This looks like the host's kubeconfig not trusting the k3d API server's certificate, probably after the cluster was recreated. S-0028, S-0033 and S-0037 were sent back on their own TH-0043, TH-0042 and TH-0041 at about the same time.

S-0036's work is done and the close-out passed at d9b8d2494a51 (`flai verify S-0036 --last`). Once the cluster's kubeconfig is fixed, I need one answer here, and then I will ask for a deploy at the head and move S-0036 to review.

### 2026-12-06T21:35:59Z agent
Resolved: The operator recreated the cluster (D-0036). S-0036 was unblocked, synced onto main, and is being closed out and deployed again.
