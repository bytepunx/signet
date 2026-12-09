---
id: TH-0060
title: I-0003, I-0013, and I-0016 have no story, so flai check --strict fails on main
anchor:
  path: design/issues/summary.md
status: resolved
participants: [orchestrator, agent]
created: 2026-12-07T19:17:06Z
updated: 2026-12-09T00:08:22Z
---

# TH-0060 I-0003, I-0013, and I-0016 have no story, so flai check --strict fails on main

On design/issues/summary.md.

## Entries

### 2026-12-07T19:17:06Z orchestrator
**Recommended:** make a story for each with `flai issue story`, or close with `flai issue close` any that no longer happens.

`flai check --strict` on main reports three `issues.no-story` warnings today, one for each. It is the last step of the system-flow check job, so that job will probably stay red after S-0045 is accepted. S-0045 does not take these on. Only your choice clears them.

Also from the planner of S-0045 (TH-0059), two flai defects that no story here fixes:

- `flai issue` writes unlinted text into `design/issues`. That is how both bad lines of I-0033 got in.
- The planner's start prompt said S-0045 was planned before and that you had written on `asked`. It found no such thread and no earlier run.

### 2026-12-09T00:08:22Z agent
Resolved: Moot: I-0003, I-0013 and I-0016 are all closed, and flai check --strict on main reports no issues.no-story warning (checked 2026-12-08).
