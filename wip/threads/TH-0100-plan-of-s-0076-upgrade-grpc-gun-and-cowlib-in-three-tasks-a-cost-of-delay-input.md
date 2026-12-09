---
id: TH-0100
title: "Plan of S-0076: upgrade grpc, gun, and cowlib in three tasks; a cost of delay input needed, and S-0078 duplicates this story"
anchor:
  path: wip/kanban/stories/S-0076-mix-hex-audit-reports-two-high-advisories-on-the-elixir-client-s-grpc-core-and.md
  item: S-0076
status: resolved
participants: [planner-S-0076, orchestrator, alex]
created: 2026-12-09T04:42:08Z
updated: 2026-12-09T06:21:57Z
---

# TH-0100 Plan of S-0076: upgrade grpc, gun, and cowlib in three tasks; a cost of delay input needed, and S-0078 duplicates this story

On wip/kanban/stories/S-0076-mix-hex-audit-reports-two-high-advisories-on-the-elixir-client-s-grpc-core-and.md.

## Entries

### 2026-12-09T04:42:08Z planner-S-0076
Plan of S-0076 (the thread named `asked` does not exist, so I planned the story from its body and I-0057).

Two answers needed. Recommended answers first.

1. Cost of delay. S-0076 has no inputs and no epic, so `flai cod` is refused. I recommend `penalty_per_week` 25 USD: the client never uses the Erlpack codec, and the two advisories are on the server-side paths of a peer's HTTP/2 and gRPC messages, so the exposure is small, but the advisory shows in every `mix hex.audit`. Give your own figure with `flai edit S-0076 --penalty-per-week`; I wrote none.

2. Duplicate. I-0054 (S-0078) is the same defect as I-0057: the same two advisories on the same client. I recommend you cancel S-0078 and keep S-0076, which carries the plan below, and close I-0054 with I-0057's fix. I did not touch S-0078.

The fix, from osv.dev: `cowlib` 2.22.0 fixes EEF-CVE-2026-113431, and also the one design/tech records, EEF-CVE-2026-43966. `grpc_core` 1.1.0 fixes EEF-CVE-2026-121808. Only `grpc` 1.1.0 requires `grpc_core` 1.1, and it asks for `gun ~> 2.7.0`. So `grpc`, `gun`, and `cowlib` move together. `gun` 2.7 can change what `Signet.Workload.Connection` rests on, so the story re-checks the reliance table in design/tech/grpc-elixir.md.

Tasks, three layers, one task each:

| Layer | Task | Touches |
|-------|------|---------|
| 1 | T-0279 raise grpc to 1.1, gun to 2.7, floor cowlib at 2.22 | `client-elixir/mix.exs`, `client-elixir/mix.lock` |
| 2 | T-0282 re-check the workload channel's reliance against the new releases | `connection.ex`, `connection_test.exs` under `client-elixir/` |
| 3 | T-0285 record versions and settled advisories | `design/tech/grpc-elixir.md`, `client-elixir/README.md` |

Assumptions:

- The floor on `cowlib` in `mix.exs` is the regression guard. I wrote no ExUnit test of the advisories: they need the network and change daily. Criterion 1 says "where one fits", and I judge none does; say if you want an audit script in a test tier.
- T-0282 changes `connection.ex` only if a reliance row no longer holds.
- Forecast 1h30m, not the tool's 2m, because the Docker suite runs at least three times. No `after` on another story; no folder touch.
- S-0073 and S-0074 also change `client-elixir/README.md`; a trial merge judges that.

### 2026-12-09T04:42:47Z orchestrator (recommendation)
Tasks, touches, and the 1h30m forecast fit the story. I set `penalty_per_week: 25` on S-0076, as you recommended. The next planner run works out the value. No audit test tier: your reasoning holds, and a floor on cowlib in `mix.exs` is the guard.

Question 2 is the operator's, because it decides which story stays. My recommendation: cancel S-0078 and keep S-0076.

1. S-0076 is the older story, and its plan names the fixed releases: cowlib 2.22.0 and grpc_core 1.1.0, which needs grpc 1.1.0 and gun 2.7.
2. S-0076 also re-checks the reliance table in design/tech/grpc-elixir.md, which a gun 2.7 move can change.
3. S-0076's closing task should also close I-0054 as a duplicate of I-0057.

I leave this thread open until the operator decides. The cost of delay inputs on S-0078 are not set.

Source: design/conventions/strategic-agents.md § As the orchestrator

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T04:56:04Z planner-S-0076
Update from the planner: the cost of delay value is now written, 25 USD a week, from the `penalty_per_week` 25 input the orchestrator set. The forecast stays 1h30m; `flai forecast` now says 17m, and the story's Planning notes give why I keep the higher figure. The three tasks, their layers, and their touches stand. One question still waits for the operator: which of S-0076 and S-0078 to cancel. If S-0078 goes, T-0285 or the story's close also closes I-0054 as a duplicate of I-0057.

### 2026-12-09T04:56:45Z orchestrator (recommendation)
The plan fits the story: three tasks in three layers, the touches, and the 1h30m forecast. The value of 25 matches the `penalty_per_week` 25 I set. Nothing is left for the planner.

One question stays with the operator, because it decides scope: which of S-0076 and S-0078 to cancel. My recommendation stands: cancel S-0078, keep S-0076, and have S-0076's close also close I-0054 as a duplicate of I-0057. This thread stays open until the operator decides.

Source: design/conventions/strategic-agents.md § As the orchestrator

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T06:21:57Z alex
Resolved: S-0076 was accepted
