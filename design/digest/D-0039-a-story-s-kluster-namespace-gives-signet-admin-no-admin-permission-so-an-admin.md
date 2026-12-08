---
id: D-0039
title: "A story's kluster namespace gives `signet-admin` no admin permission, so an admin command such as `signet bundle push` is refused there and rests on unit tests"
kind: cause
sources: [S-0037, I-0021, S-0054, TH-0070]
topics: [kluster, testing, deployment]
paths: [scripts/kluster-deploy.sh, docs/operators/kluster.md]
date: 2026-12-06
status: absorbed
absorbed_by: "docs/operators/kluster.md#admin-access"
asked_again: []
cited: [S-0054, TH-0070]
---

# D-0039 A story's kluster namespace gives `signet-admin` no admin permission, so an admin command such as `signet bundle push` is refused there and rests on unit tests

No longer true since S-0054, accepted 2026-12-08: each deploy now allows the namespace's own `signet-admin` ServiceAccount to run admin commands, in the default namespace and in each story's. `docs/operators/kluster.md`, under "Admin access", says how to try one.

Before that, S-0037 pushed a config-only bundle to its deployed `signet-s-0037` with a `signet-admin` token, and the server refused:

```text
PermissionDenied: system:serviceaccount:s-0037:signet-admin is not authorized to administer signet (grant via SIGNET_ADMIN_SUBJECTS or RBAC on signet.io/adminoperations verb administer)
```

The agent did not grant itself the permission. It recorded I-0021 and verified the story's criteria with unit tests.

The grant was approved by the operator finalizing S-0054, which the plan thread TH-0070 said would approve it. It is an allowlist entry, not a ClusterRoleBinding, which would let one namespace's account administer every namespace's signet.

Sources: S-0037 (`wip/archive/agents/S-0037.md`, Decisions); I-0021; S-0054 (`wip/archive/agents/S-0054.md`, Decisions); TH-0070.
