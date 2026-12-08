---
id: I-0026
title: flai creates an epic with touches that flai edit then refuses to change or clear
class: defect
status: closed
count: 1
first_reported: 2026-12-06T22:48:32Z
last_reported: 2026-12-06T22:48:32Z
updated: 2026-12-08T03:53:23Z
---

# I-0026 flai creates an epic with touches that flai edit then refuses to change or clear

## Description
flai creates an epic with touches that flai edit then refuses to change or clear

## Instances

### 2026-12-06T22:48:32Z
Story: S-0026.
Seen on flai 1.115.15 while reproducing I-0001, on a scratch clone. flai epic new --touches and the MCP item_new write touches on an epic and flai check passes it, but flai edit --touches on that epic, to change or to clear them, is refused with: E-0005 is an epic; touches belong to stories and tasks. The defect is in flai, not in this repository. Workaround: give an epic no touches.

## Remediation

Story S-0058 remediates this issue, created from it at 2026-12-07T23:52:34Z.
Closed 2026-12-08T03:53:23Z: S-0058: a rule in design/conventions/work-management.md gives an epic no touches and says how to clear an open epic that has some. flai is not fixed: on 1.115.16, flai epic new --touches and the MCP item_new still write them, and flai edit and flai touches still refuse to change or clear them. That fix belongs to system-flow, where no record of it was found. No test tier here covers flai, so none was added.
