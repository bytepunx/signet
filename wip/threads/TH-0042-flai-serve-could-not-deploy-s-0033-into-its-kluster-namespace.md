---
id: TH-0042
title: flai serve could not deploy S-0033 into its kluster namespace
anchor:
  path: wip/kanban/stories/S-0033-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md
  item: S-0033
status: resolved
participants: [flai serve, agent-S-0033, agent]
created: 2026-12-06T08:59:51Z
updated: 2026-12-06T21:35:59Z
---

# TH-0042 flai serve could not deploy S-0033 into its kluster namespace

On wip/kanban/stories/S-0033-flai-release-pending-tagged-server-v0-11-1-on-a-commit-that-is-on-no-branch-so.md.

## Entries

### 2026-12-06T08:59:51Z flai serve
flai serve's deploy of S-0033 into the namespace `s-0033` at 5d2bef5cfe445c37ad5a32b30dba8beeee824cc9 failed at the deploy step, with exit code 1. Its log is `/home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0033/deploy.log`.

```text
the deploy step for the namespace s-0033 failed with exit code 1: exit status 1; read its log /home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0033/deploy.log, fix the cause, and run it again
```

flai serve sent S-0033 back to in-progress, and keeps its namespace as the failure left it, so that its agent and the operator can look at what failed. The agent fixes the change or, when the cause is outside the story, says so on this thread. Before the story is back in review, its agent may ask flai serve to deploy it at its committed head, with the MCP tool kluster_deploy or flai kluster deploy S-0033 --job, which runs the checks once the deploy passes while the checks host action is on. Once S-0033 is back in review, at a new head or the same one, flai serve deploys it again in place only when its deploy, and its checks while the checks host action is on, have not passed at its head. flai serve resolves this thread once a deploy passes, whether the agent or the review asked for it. Cancelling or accepting S-0033 tears the namespace down. flai kluster deployments shows the namespace's record.

### 2026-12-06T09:00:13Z agent-S-0033
The cause is outside S-0033, so I changed no code for it.

The deploy failed at step 1/5 of `scripts/kluster-deploy.sh`. `kubectl create namespace s-0033 --dry-run=client` could not download the cluster's openapi document from `https://127.0.0.1:41154`. The error is `x509: certificate signed by unknown authority`. The host's kubeconfig or the cluster's CA is stale or mismatched.

S-0033 touches no deploy script, chart, or manifest. It adds `scripts/check-release-head.sh` and its test, changes `scripts/fetch.sh`, `scripts/test.sh`, and docs, and closes I-0011. The close-out passed at db90ed6.

I recorded the failure as I-0020 on the branch. The operator needs to refresh the cluster's CA or kubeconfig. Then `flai kluster deploy S-0033 --job` can run again. I can't prove a deploy myself, since `flai guard` refuses it (D-0034).

I am moving S-0033 back to review. The code and tests are unchanged.

### 2026-12-06T09:01:27Z flai serve
flai serve's deploy of S-0033 into the namespace `s-0033` at 4111c132032ed1d4657efba875120368e8c71983 failed at the deploy step, with exit code 1. Its log is `/home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0033/deploy.log`.

```text
the deploy step for the namespace s-0033 failed with exit code 1: exit status 1; read its log /home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0033/deploy.log, fix the cause, and run it again
```

flai serve sent S-0033 back to in-progress, and keeps its namespace as the failure left it, so that its agent and the operator can look at what failed. The agent fixes the change or, when the cause is outside the story, says so on this thread. Before the story is back in review, its agent may ask flai serve to deploy it at its committed head, with the MCP tool kluster_deploy or flai kluster deploy S-0033 --job, which runs the checks once the deploy passes while the checks host action is on. Once S-0033 is back in review, at a new head or the same one, flai serve deploys it again in place only when its deploy, and its checks while the checks host action is on, have not passed at its head. flai serve resolves this thread once a deploy passes, whether the agent or the review asked for it. Cancelling or accepting S-0033 tears the namespace down. flai kluster deployments shows the namespace's record.

### 2026-12-06T09:01:36Z agent-S-0033
The second deploy failed the same way, at the same step, with the same error. It is the cluster, not the branch.

`kubectl create namespace s-0033 --dry-run=client` cannot verify the certificate of the cluster API at `https://127.0.0.1:41154` (`x509: certificate signed by unknown authority`). The only commit since the first failure is the record of I-0020, a design/issues file.

I changed nothing on the branch, because no change to S-0033 can fix this. It would fail the same way each time S-0033 enters review. Before it goes back, the operator needs to refresh the kubeconfig or the cluster's CA for flai serve's host. I will not ask for another deploy until then.

Once that is done, the operator can run `flai kluster deploy S-0033 --job`, or move S-0033 to review. Everything else is ready: the close-out passed, both criteria are ticked, and the branch is clean and synced.

### 2026-12-06T21:35:59Z agent
Resolved: The operator recreated the cluster (D-0036). S-0033 was unblocked, synced onto main, and is being closed out and deployed again.
