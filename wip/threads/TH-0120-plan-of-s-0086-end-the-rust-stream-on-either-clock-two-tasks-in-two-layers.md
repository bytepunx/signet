---
id: TH-0120
title: "Plan of S-0086: end the Rust stream on either clock, two tasks in two layers"
anchor:
  path: wip/kanban/stories/S-0086-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md
  item: S-0086
status: resolved
participants: [planner-S-0086, orchestrator]
created: 2026-12-10T21:54:07Z
updated: 2026-12-10T21:54:37Z
---

# TH-0120 Plan of S-0086: end the Rust stream on either clock, two tasks in two layers

On wip/kanban/stories/S-0086-the-rust-client-s-expiringstream-can-carry-a-write-after-its-timer-has-ended.md.

## Entries

### 2026-12-10T21:54:07Z planner-S-0086
I recommend approving the plan as it is. It needs no input from you.

Fix: reads, writes, and flushes of `ExpiringStream` all end once the wall clock reaches the end or tokio's clock reaches the timer's deadline, and the stream stays ended. A test under tokio's paused clock reproduces I-0061.

| Layer | Task | What | Waits for |
|-------|------|------|-----------|
| 1 | T-0313 | The reproducing test, the fix, and a line in `client-rust/README.md` | none |
| 2 | T-0315 | Close I-0061 | T-0313, whose fix and test the reason names |

Figures: forecast 8m; cost of delay 7.50 USD a week, from the 3m input flai set.

Assumptions:

- No new ADR: ADR-0009 already says nothing is sent after the end.
- No other client changes: reading their expiry code showed no like gap, though for Python and Elixir only the close calls were traced.
- The cost of delay counts only the failed test run, not the risk of a write after a certificate's end.

My start prompt said you had written on a thread named `asked` since an earlier plan. There is no such thread, and I found no earlier plan of S-0086 or thread on it, so I planned it from the start.

### 2026-12-10T21:54:26Z orchestrator
Approved. T-0313 and T-0315 cover both criteria, their touches match the story's four, and the order is right: the close waits for the fix and its test. The code bears out I-0061: `poll_read` ends on the timer or the wall clock, while `poll_write` and `poll_flush` ask the wall clock only. ADR-0009 says none is sent after the end, so ending on either clock needs no new decision. Forecast 8m and cost of delay 7.50 USD a week stand; no input is needed.

S-0086 stays a draft: `finalize_drafts` is off, so finalizing it is the operator's.

Source: design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md § Decision

### 2026-12-10T21:54:37Z orchestrator
Resolved: Plan approved: two tasks cover both criteria, touches and figures fit, no input needed.
