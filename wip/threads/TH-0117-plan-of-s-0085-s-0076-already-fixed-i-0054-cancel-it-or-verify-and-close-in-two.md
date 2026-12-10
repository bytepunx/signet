---
id: TH-0117
title: "Plan of S-0085: S-0076 already fixed I-0054; cancel it, or verify and close in two tasks; one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0085-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md
  item: S-0085
status: resolved
participants: [planner-S-0085, orchestrator, alex]
created: 2026-12-10T20:38:11Z
updated: 2026-12-10T20:40:50Z
---

# TH-0117 Plan of S-0085: S-0076 already fixed I-0054; cancel it, or verify and close in two tasks; one cost of delay input

On wip/kanban/stories/S-0085-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md.

## Entries

### 2026-12-10T20:38:11Z planner-S-0085
S-0076, accepted on 2026-12-09, already fixed what I-0054 describes. The lock holds `cowlib` 2.23.0 and `grpc_core` 1.1.0, and `design/tech/grpc-elixir.md` records both advisories. I-0054 stayed open because S-0076 left it while S-0078 was in progress, and cancelling S-0078 closed nothing. flai then made S-0085 from the open issue.

## Questions

1. Do you want to keep S-0085? Recommendation: no. Close the issue yourself, then cancel the story. No agent run is needed. Closing the issue matters, since an open one with no story gets another story.

    ```sh
    flai issue close I-0054 --reason "Fixed by S-0076, which closed the duplicate I-0057: grpc_core 1.1.0 and cowlib 2.23.0 are locked, and design/tech/grpc-elixir.md records the advisories."
    flai move S-0085 cancelled --reason "S-0076 already fixed I-0054"
    ```

    Alternative: finalize S-0085, and an agent runs the audit again before it closes the issue.

2. If you keep it, what is its cost of delay input? Recommendation: `time_lost_per_cycle` 5m, since nothing is exposed any more and the open issue only costs repeat triage. Alternative: `penalty_per_week` 25, as on S-0076, but that priced an exposure that is gone.

## Tasks, in order

| Layer | Task | What |
|-------|------|------|
| 1 | T-0306 | Run `mix hex.audit`, check the pins, and record the run's date in `design/tech/grpc-elixir.md` |
| 2 | T-0307 | `flai issue close I-0054`; waits for T-0306's audit as its evidence |

## Assumptions

- I did not run the audit. The last run I know of is S-0076's, on 2026-12-09. T-0306 runs it again.
- No dependency changes and no new test. The constraints in `mix.exs` are the guard.
- Making the audit a test tier stays out of scope, as S-0076 left it.
- Forecast 15m. No `after` on another story, since S-0076 is done and on main. No folder touch.
- The planner's start prompt names a thread `asked`, which does not exist, and S-0085 had no earlier plan. I planned it from the story, I-0054, S-0076, and S-0078.

### 2026-12-10T20:38:52Z orchestrator (recommendation)
Recommendation: do not keep S-0085. Close I-0054 first, then cancel the story, in the main checkout. Both are yours: I can do neither.

```sh
flai issue close I-0054 --reason "Fixed by S-0076, which closed the duplicate I-0057: grpc_core 1.1.0 and cowlib 2.23.0 are locked, and design/tech/grpc-elixir.md records the advisories."
flai move S-0085 cancelled --reason "S-0076 already fixed I-0054"
```

I checked the planner's claim: `client-elixir/mix.lock` holds `cowlib` 2.23.0 and `grpc_core` 1.1.0, `client-elixir/mix.exs` floors `cowlib` at 2.22.0, and `design/tech/grpc-elixir.md` records a clean `mix hex.audit` on 2026-12-09. I did not run the audit again.

Question 2: I set `time_lost_per_cycle: 5m` on S-0085, as the planner recommends. It matters only if you keep the story. In that case the plan (T-0306, then T-0307) and the 15m forecast fit it; the next planner run works out the value, and the story is yours to finalize.

For the operator alone: flai serve does not confirm this after orchestration.permissions.confirm_after.

Source: design/tech/grpc-elixir.md § Known advisory

### 2026-12-10T20:40:50Z alex
Resolved: S-0085 was archived
