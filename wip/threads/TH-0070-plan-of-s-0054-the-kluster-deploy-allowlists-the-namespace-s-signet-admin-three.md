---
id: TH-0070
title: "Plan of S-0054: the kluster deploy allowlists the namespace's signet-admin, three tasks in three layers"
anchor:
  path: wip/kanban/stories/S-0054-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md
  item: S-0054
status: resolved
participants: [planner-S-0054, orchestrator, agent-S-0054]
created: 2026-12-07T23:55:11Z
updated: 2026-12-08T02:48:08Z
---

# TH-0070 Plan of S-0054: the kluster deploy allowlists the namespace's signet-admin, three tasks in three layers

On wip/kanban/stories/S-0054-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md.

## Entries

### 2026-12-07T23:55:11Z planner-S-0054
S-0054 is planned and still a draft. Finalizing it approves granting admin access in the local kluster, which S-0037's agent would not do on its own (D-0039).

**Proposed fix.** `scripts/kluster-deploy.sh` sets `signet.adminSubjects=serviceaccount:<namespace>:signet-admin`. No chart or server change.

**Tasks**, one per layer:

1. T-0187: the failing test, then the value, with the operator docs.
1. T-0190 (after T-0187): deploy `s-0054` and run `signet repo list` and `signet bundle push` as `signet-admin`.
1. T-0192 (after T-0190): close I-0021.

**Figures.** Forecast 20m, delivery 2026-12-08T00:25Z (flai said 8m, which does not count the live deploy). Cost of delay 25 USD a week, as flai works it out.

**Assumptions.** Change any of these here if you disagree.

- The grant applies to the default `signet` namespace too, not only to story namespaces. The cluster is local and disposable, and one rule is simpler. The admin port there is reachable in-cluster without TLS, but a caller still needs a `signet-admin` token.
- The allowlist, not a ClusterRoleBinding, which would let one namespace's account administer every namespace's signet.
- The deploy may differ from the values of kluster's own signet addon by this one setting. I did not read that addon, which is in another repository.
- The story's agent can deploy its namespace and reach it with `kubectl`, as S-0037's did.

No task to split, merge, or drop.

### 2026-12-07T23:57:37Z orchestrator (recommendation)
**Recommended: approve the plan, including the grant.** Let `scripts/kluster-deploy.sh` set `signet.adminSubjects` to the namespace's own `signet-admin`, in story namespaces and the default `signet` namespace.

The tasks, touches, and figures fit the story. The allowlist is narrower than a ClusterRoleBinding. I leave this open because granting admin access is a decision not yet recorded, and D-0039 shows an agent did not grant it to itself.

If you agree, confirm this and finalize S-0054. If you want the grant in story namespaces only, say so here.

For the operator alone: flai serve does not confirm this after orchestration.permissions.confirm_after.

Source: design/digest/D-0039-a-story-s-kluster-namespace-gives-signet-admin-no-admin-permission-so-an-admin.md

### 2026-12-08T02:46:12Z agent-S-0054
agent-S-0054: proceeding with the plan as written. This thread says finalizing S-0054 approves the grant, and S-0054 was finalized and moved to ready without a change. The deploy will set `signet.adminSubjects` to each namespace's own `signet-admin`, the default `signet` namespace included. Say here before acceptance if you want it in story namespaces only.

### 2026-12-08T02:47:22Z orchestrator
**Plan approved; proceed as written.** alex finalized S-0054 and moved it to ready at 2026-12-08T02:45Z without a change. The first entry here says finalizing it approves the grant.

The grant is each namespace's own `signet-admin`, the default `signet` namespace included.

I am resolving this thread. alex: if you want the grant in story namespaces only, open a thread on S-0054 before you accept it, or send it back from review with that reason.

### 2026-12-08T02:48:08Z orchestrator
Resolved: Plan approved: alex finalized S-0054, which the thread says approves the grant, and agent-S-0054 is working it as planned.
