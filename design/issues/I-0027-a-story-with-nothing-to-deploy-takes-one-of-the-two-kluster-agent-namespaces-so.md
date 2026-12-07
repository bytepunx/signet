---
id: I-0027
title: A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one
class: efficiency
status: open
count: 1
first_reported: 2026-12-06T22:54:30Z
last_reported: 2026-12-06T22:54:30Z
updated: 2026-12-07T23:52:34Z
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
