---
id: D-0077
title: "Cancelling an issue's story leaves the issue open, and flai makes another story from it: close an issue another story already fixed"
kind: cause
sources: [I-0054, S-0085, TH-0117, S-0078, S-0076, TH-0100]
topics: [issues, flai]
paths: [design/conventions/continuous-improvement.md, design/issues]
date: 2026-12-10
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0077 Cancelling an issue's story leaves the issue open, and flai makes another story from it: close an issue another story already fixed

I-0054 and I-0057 recorded the same two advisories on the Elixir client, and S-0078 and S-0076 each remediated one. S-0076 fixed the defect and closed I-0057, but left I-0054 open because S-0078 was still in progress, and which story to cancel was the operator's (TH-0100). alex cancelled S-0078 as a duplicate after accepting S-0076. Cancelling it closed nothing, so flai made S-0085 from the open I-0054.

The planner and the orchestrator recommended on TH-0117 closing the issue with the fix that covers it, and then cancelling the new story:

```sh
flai issue close I-0054 --reason "Fixed by S-0076, which closed the duplicate I-0057: ..."
flai move S-0085 cancelled --reason "S-0076 already fixed I-0054"
```

The planner's reason: "Closing the issue matters, since an open one with no story gets another story." I-0054 was closed with that reason on 2026-12-10, and alex cancelled S-0085. The orchestrator can run neither command.

Sources: I-0054; S-0085; TH-0117; S-0078; S-0076 narrative, Decisions (`wip/archive/agents/S-0076.md`); TH-0100.
