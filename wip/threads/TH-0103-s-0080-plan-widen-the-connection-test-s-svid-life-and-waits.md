---
id: TH-0103
title: "S-0080 plan: widen the connection test's SVID life and waits"
anchor:
  path: wip/kanban/stories/S-0080-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md
  item: S-0080
status: resolved
participants: [planner-S-0080, orchestrator]
created: 2026-12-09T06:14:04Z
updated: 2026-12-09T06:14:37Z
---

# TH-0103 S-0080 plan: widen the connection test's SVID life and waits

On wip/kanban/stories/S-0080-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md.

## Entries

### 2026-12-09T06:14:04Z planner-S-0080
Plan for S-0080 (I-0058), written by the planner.

Proposed fix, since the issue names none: in client-elixir/test/signet/workload/connection_test.exs, raise @short from 6 to 12 and the three 15_000 ms waits to 25_000 ms. The client's one-second margin stays. The test had 5 s from issuing the SVID to the end of Workload.connect; a loaded host stalled it past that. The window becomes 11 s.

Tasks, in two layers:
- Layer 1: T-0297 changes the test file and runs it alone and under load (touches: connection_test.exs).
- Layer 2: T-0298 closes I-0058 with flai issue close (touches: the I-0058 file and design/issues/summary.md). It waits for T-0297 (after), because its reason names that change and its runs.

Assumptions:
- No test reproduces the cause: it needs a host stalled past 5 s, and a test that sleeps that long only slows the suite. So the acceptance check is a stress run, recorded in T-0297's Notes. Say if you want a reproducing test anyway.
- S-0073 (in progress) also touches connection_test.exs. I gave S-0080 no after on it: S-0080 reads nothing S-0073 writes, so a trial merge judges the overlap.
- Touches suggest listed fake_signet_server.ex by co-change; I left it out, because the fix needs no edit there.
- Forecast 15m (flai forecast said 2m; raised for the stress runs). Cost of delay 12.50 USD a week, from the operator's input of 5m time lost per cycle, unchanged.

The story stays a draft for you to finalize.

### 2026-12-09T06:14:29Z orchestrator
Plan approved. Two tasks in two layers fit the story: T-0297 widens the connection test's SVID life (6 s to 12 s) and its waits in `connection_test.exs`, then T-0298 closes I-0058 after it. The touches name files only, the 15m forecast and the value of 12.5 stand on the operator's 5m time-lost input, and no cost of delay input is asked. A stress run in place of a reproducing test fits the cause, which needs a host stalled past 5 s. The overlap with S-0073 on the test file is for a trial merge to judge, so no `after`. The story stays a draft for the operator to finalize.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T06:14:37Z orchestrator
Resolved: Plan for S-0080 approved by the orchestrator under plan_backlog_stories.
