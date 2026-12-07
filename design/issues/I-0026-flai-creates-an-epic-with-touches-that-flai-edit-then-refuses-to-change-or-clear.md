---
id: I-0026
title: flai creates an epic with touches that flai edit then refuses to change or clear
class: defect
status: open
count: 1
first_reported: 2026-12-06T22:48:32Z
last_reported: 2026-12-06T22:48:32Z
updated: 2026-12-07T23:52:34Z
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
