---
id: I-0027
title: A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one
class: efficiency
status: closed
count: 1
first_reported: 2026-12-06T22:54:30Z
last_reported: 2026-12-06T22:54:30Z
updated: 2026-12-08T02:54:42Z
---

# I-0027 A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one

## Description
A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one

## Instances

### 2026-12-06T22:54:30Z
Story: S-0024.
The prime pack asks every story to deploy at its head before review. S-0024 changes only design/issues markdown, and its agent deployed at a37cfdd at 22:50:39Z, filling the second of kluster.agent_namespaces' two slots (S-0025 held the other). S-0038's deploy of a Rust client fix was refused at 22:52:12Z, and S-0038 moved to review without it. S-0024's namespace was torn down once the refusal was seen. A fix to consider: ask for a deploy only when the branch changes something the deploy builds or its checks read.

## Remediation

Story S-0059 remediates this issue, created from it at 2026-12-07T23:52:34Z.
Closed 2026-12-08T02:54:42Z: Fixed by S-0059. A story now asks for a kluster deploy only when scripts/kluster-needed.sh says its branch changes what the deploy reads, or an acceptance criterion needs a running system, and tears the namespace down once it has shown what it was for (design/conventions/work-management.md, Project additions). scripts/test-kluster-needed.sh reproduces the instance: a branch that changes only design/issues markdown needs no deploy. flai's story pack still asks every story to deploy, so the fix rests on agents following this project's rule.
