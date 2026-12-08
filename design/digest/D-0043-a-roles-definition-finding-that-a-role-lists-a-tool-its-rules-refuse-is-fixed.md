---
id: D-0043
title: "A `roles.definition` finding that a role lists a tool its rules refuse is fixed by granting the tool in the role file, which a flai template update may rewrite"
kind: cause
sources: [I-0014, S-0025, I-0029, S-0060]
topics: [roles, orchestration]
paths: [design/workflows/roles/orchestrator.md]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0060, T-0202, TH-0072]
---

# D-0043 A `roles.definition` finding that a role lists a tool its rules refuse is fixed by granting the tool in the role file, which a flai template update may rewrite

`flai check` reported at close-out that `definition.tools` of the orchestrator's role file listed `mcp__flai__verify`, which no rule of the role granted, although the file told the orchestrator to call it while `accept_reviews` is on (I-0014).

S-0025 fixed it by adding `verify` to the `tools` of the `orchestration.permissions.accept_reviews` rule in `design/workflows/roles/orchestrator.md`. The edit is above the file's baseline marker, and a flai template update may rewrite the file and bring the finding back.

This is a different cause from the copied definitions under `.claude/agents/` that D-0025 covers: relinking does not fix it.

The close-out of S-0024 had also recorded the finding as I-0029, from a check it ran before that commit reached `main`. S-0060 closed I-0029 as fixed already.

Sources: I-0014, S-0025 (commit "fix: [S-0025] grant verify to the orchestrator role under accept_reviews"); I-0029, S-0060.
