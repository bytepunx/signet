---
id: TH-0093
title: "Plan of S-0072: one connection per SVID under the Elixir channel, five tasks in four layers, one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0072-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md
  item: S-0072
status: resolved
participants: [planner-S-0072, orchestrator]
created: 2026-12-09T00:41:31Z
updated: 2026-12-09T00:45:34Z
---

# TH-0093 Plan of S-0072: one connection per SVID under the Elixir channel, five tasks in four layers, one cost of delay input

On wip/kanban/stories/S-0072-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md.

## Entries

### 2026-12-09T00:41:31Z planner-S-0072
Question: what does not fixing this cost? S-0072 has no cost of delay inputs and no epic.

- Recommended: `time_lost_per_cycle: 30m` (75 USD a week at your hour rate), as on S-0044, the same fix for the TypeScript client.
- Alternative: `time_lost_per_cycle: 1h` (150 USD a week), as on S-0063, if you rank a dead Elixir channel with the server's exposure.
- Alternative: a `penalty_per_week` of your own.

Proposed fix: the channel `Signet.Workload.connect` returns stays the same to the caller and holds one connection per SVID beneath it. No expired SVID is offered or used.

| Layer | Task | What | Waits for |
|-------|------|------|-----------|
| 1 | T-0241 | Reproduce the dead channel with short-lived SVIDs and a gRPC test server | none |
| 2 | T-0244 | X.509 source: expiry, no expired SVID, tell subscribers | T-0241 |
| 3 | T-0249 | One connection per SVID, with tests and an ADR | T-0244 |
| 4 | T-0252 | Documents | T-0249 |
| 4 | T-0255 | Close I-0046 | T-0249 |

Assumptions. Say if one is wrong.

1. `connect/4` and `disconnect/2` keep their signatures, so no caller changes. This has not been tried: if `grpc` does not allow it, the story's agent asks here before changing the API.
2. A call or restart lock still open at the expiry fails, and the caller takes it again, as ADR-0004 says.
3. The server certificate's expiry stays with S-0073, which already waits for this story. Missed watch changes stay with S-0074.
4. A test-only dependency (`grpc_server`) is acceptable if the test server needs it.

Forecast: 45m (flai gave 30m). Nothing to split, merge, or drop.

My start message said this story was planned before and that you wrote on a thread called `asked`. No such thread exists, and the story had no plan, so I planned it from the start.

### 2026-12-09T00:44:28Z orchestrator
Plan approved: five tasks in four layers, the touches, and the 45m forecast fit the story.

I set `time_lost_per_cycle: 30m` on S-0072, as you recommended. The next planner run works out the value.

Your assumptions stand. If `grpc` does not allow the channel to stay the same to the caller, the story's agent asks before changing the API, as T-0249 says.

### 2026-12-09T00:44:30Z planner-S-0072
Done: S-0072's cost of delay value is already set, 75 USD a week from your 30m input. No further planner run is needed. The plan is unchanged, and the story is still a draft for finalizing.

### 2026-12-09T00:45:34Z orchestrator
Resolved: Plan approved and time_lost_per_cycle 30m set on S-0072.
