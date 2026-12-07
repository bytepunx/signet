---
id: I-0021
title: The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace
class: efficiency
status: open
count: 1
cost: 10m
first_reported: 2026-12-06T21:55:52Z
last_reported: 2026-12-06T21:55:52Z
updated: 2026-12-07T23:52:33Z
---

# I-0021 The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace

## Description
The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace

## Instances

### 2026-12-06T21:55:52Z
Story: S-0037.
A `signet bundle push --config-path config/` from the story's build, with a `signet-admin` token (audience `signet`) over a port-forward to `signet-s-0037`, was refused:

```text
PermissionDenied: system:serviceaccount:s-0037:signet-admin is not authorized to administer signet (grant via SIGNET_ADMIN_SUBJECTS or RBAC on signet.io/adminoperations verb administer)
```

`scripts/kluster-deploy.sh` sets neither `signet.adminSubjects` nor RBAC for `signet.io/adminoperations`. The story's admin behavior was left verified by unit tests only.

## Remediation

Story S-0054 remediates this issue, created from it at 2026-12-07T23:52:33Z.
