---
id: I-0001
title: item_new refuses an epic given touches with unrelated doc.topic findings
class: defect
status: closed
count: 1
cost: 10m
first_reported: 2026-10-27T19:48:36Z
last_reported: 2026-10-27T19:48:36Z
updated: 2026-12-06T22:48:36Z
---

# I-0001 item_new refuses an epic given touches with unrelated doc.topic findings

## Description
item_new refuses an epic given touches with unrelated doc.topic findings

## Instances

### 2026-10-27T19:48:36Z
Calling the MCP item_new for an epic with a touches list was refused twice with three doc.topic findings naming design/tech/elixir.md, grpc-elixir.md, and protobuf-elixir.md ("topic client-elixir is used by nothing"), although client-elixir is a registered project and flai check --strict on the same tree was clean. The CLI flai epic new without touches succeeded, and flai edit then said the real rule: "E-0002 is an epic; touches belong to stories and tasks". The MCP refusal reported the wrong finding. Workaround: create epics without touches.

## Remediation

Story S-0026 remediates this issue, created from it at 2026-11-05T19:24:46Z.
Closed 2026-12-06T22:48:36Z: Fixed in flai by a release after 1.71.0: the installed flai 1.115.15 creates the epic where 1.71.0 refuses it, reproduced on a scratch clone. The trigger was a topic new to the project, not touches: it changed the text of doc.topic findings the long-running MCP server already had, its manifest read before S-0001's acceptance registered client-elixir, so 1.71.0 took them for new. The defect was in flai, so nothing in this repository changed and no test here fits. The calls and results are in T-0127's notes (S-0026).
