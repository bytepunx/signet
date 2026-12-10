---
id: D-0066
title: A criterion asking that a cause no longer occurs, which signet's change cannot ensure, is reworded to what the change does, not ticked with a limit
kind: answer
sources: [TH-0085, TH-0079, S-0053, I-0020]
topics: [planning, issues, flai, threads]
paths: [docs/operators/kluster.md]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: [S-0068, TH-0119]
---

# D-0066 A criterion asking that a cause no longer occurs, which signet's change cannot ensure, is reworded to what the change does, not ticked with a limit

Criterion 1 of S-0053 asked that the cause I-0020 describes no longer occur. That cause was in the kubeconfig flai writes, which signet does not write. The planner, then the orchestrator (TH-0079), and the story's agent (TH-0085) recommended rewording it. The answer on TH-0085, at 2026-12-09T00:10:17Z, says it was given on alex's behalf, by their choice:

> Yes: reword criterion 1 to "A deploy that meets an untrusted API certificate stops before it applies anything and names the cause and the remedy, with a test that reproduces it."

alex accepted the story. Its agent had advised against ticking the criterion as written, with the limit in the story's Notes, as D-0063 records for other stories: the rule there kept the state from arising, and this fix does not.

Finalizing the draft had not changed the criterion, although TH-0079 was still waiting. The agent asked again before finishing, and meanwhile built what every answer needed.

Sources: TH-0085, TH-0079, S-0053 (`wip/archive/agents/S-0053.md`, Decisions), I-0020.
