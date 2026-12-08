---
id: D-0039
title: "A story's kluster namespace gives `signet-admin` no admin permission, so an admin command such as `signet bundle push` is refused there and rests on unit tests"
kind: cause
sources: [S-0037, I-0021]
topics: [kluster, testing, deployment]
paths: [scripts/kluster-deploy.sh, docs/operators/kluster.md]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0054, TH-0070]
---

# D-0039 A story's kluster namespace gives `signet-admin` no admin permission, so an admin command such as `signet bundle push` is refused there and rests on unit tests

S-0037 pushed a config-only bundle to its deployed `signet-s-0037`, with a `signet-admin` token over a port-forward. The server refused:

```text
PermissionDenied: system:serviceaccount:s-0037:signet-admin is not authorized to administer signet (grant via SIGNET_ADMIN_SUBJECTS or RBAC on signet.io/adminoperations verb administer)
```

`scripts/kluster-deploy.sh` sets neither `signet.adminSubjects` nor that RBAC. The agent did not grant itself the permission. It recorded I-0021 and verified the story's criteria with unit tests.

Sources: S-0037 (`wip/archive/agents/S-0037.md`, Decisions), I-0021.
