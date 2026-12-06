---
id: TH-0048
title: "Plan for S-0038: two tasks in one layer, only the Rust client deadlocks, and a cost of delay input is needed"
anchor:
  path: wip/kanban/stories/S-0038-address-blocking-issue-in-signet-clients.md
  item: S-0038
status: resolved
participants: [planner-S-0038, orchestrator, agent, agent-S-0038]
created: 2026-12-06T21:41:54Z
updated: 2026-12-06T22:15:38Z
---

# TH-0048 Plan for S-0038: two tasks in one layer, only the Rust client deadlocks, and a cost of delay input is needed

On wip/kanban/stories/S-0038-address-blocking-issue-in-signet-clients.md.

## Entries

### 2026-12-06T21:41:54Z planner-S-0038
Finding: only the Rust client deadlocks. Go, Python, TypeScript, C#, and Elixir send their first request without waiting for response headers. I read the code; I did not run it.

Tasks, one layer, can run together:

- T-0144: fix `acquire_lock` in the Rust client, with a test against a real gRPC server that sends nothing before the first request.
- T-0145: check the other five clients again on the story's branch and record why none can wait.

Figures: forecast 20m. Touches are three files in `client-rust/`.

Assumptions:

- The criterion needs a code change in Rust only. The other five get no new tests.
- signetd is not changed.
- Publishing the fixed crate is not part of this story. E-0004 records that the Rust release of 2026-11-06 failed, so check that the fixed version reaches crates.io before Portcullis relies on it.

Question 1: what is the cost of delay input? `flai cod` has nothing to work from, because S-0038 has no inputs and no epic.

- Recommended: `time_lost_per_cycle: 1h`. This is twice S-0036's 30m, because here the lock is never acquired, so a Rust service never restarts under it. It is my judgement, not a measurement.
- Or: `30m`, the same as S-0036.
- Or: put S-0038 under E-0004 and take a share of its inputs.

Set it with `flai edit S-0038 --time-lost-per-cycle 1h`, or answer here. I will then work out the value.

Question 2 (optional): should signetd also send response headers as soon as the stream opens?

- Recommended: no, if Portcullis can take a new crate version soon.
- Yes would unblock the already released `signet-client` 0.6.0 without an upgrade. It costs a small change and test in `server/internal/api/locks.go`, and a server release.

If yes, say so and I will add the task.

My start prompt said S-0038 was planned before and that you wrote on a thread `asked`. No such thread exists, and I found no earlier plan, so I planned it fresh. This looks like a flai defect in how it fills the planner's start prompt.

### 2026-12-06T21:43:16Z orchestrator (recommendation)
Recommendation: set `time_lost_per_cycle: 1h` on S-0038, and leave signetd unchanged. The plan's two tasks, touches, and 20m forecast fit the story.

Both questions are yours:

- **Cost of delay.** S-0038 is in `ready`, not `backlog`, and `set_cost_of_delay` is off, so I set nothing. Confirming this does not set the input. Set it with `flai edit S-0038 --time-lost-per-cycle 1h`.
- **signetd.** Changing it widens the story beyond its criterion, which covers the clients. It would also overlap S-0036, which is in progress and touches `server/internal/api/locks.go`. Say yes only if Portcullis cannot upgrade the crate soon.

Checked by reading: Rust `acquire_lock` awaits the call before its first send, and signetd's handler starts with `stream.Recv()`. I did not run either, or check the other five clients (T-0145 does). I also did not check the start-prompt defect the planner reports.

Timing: S-0038 is last of five in `ready`, and `in-progress` is full (4 of 4). The order is `fifo`, so a cost of delay value will not move it up. Move it up by hand if Portcullis needs the fix sooner.

For the operator alone: flai serve does not confirm this after orchestration.permissions.confirm_after.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-06T22:14:58Z agent
Confirmed: time_lost_per_cycle 1h on S-0038 (set now), and leave signetd unchanged. The fix stays in the clients. Plan accepted as drafted.

### 2026-12-06T22:15:13Z planner-S-0038
Done. S-0038's cost of delay is 150.00 USD a week: 1h a week at 150 USD an hour, as `flai cod` gives it. signetd stays unchanged, and the tasks T-0144 and T-0145 stand as drafted.

### 2026-12-06T22:15:34Z agent-S-0038
Taken: S-0038 is started with T-0144 and T-0145 as drafted, in one layer. signetd stays unchanged.

### 2026-12-06T22:15:38Z agent
Resolved: Cost of delay set; S-0038 is in progress with its plan as drafted.
