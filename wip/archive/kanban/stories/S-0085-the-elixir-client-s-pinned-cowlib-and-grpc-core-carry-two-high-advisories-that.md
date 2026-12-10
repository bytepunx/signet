---
id: S-0085
type: story
nature: remediation
title: The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record
status: cancelled
owner: alex
created: 2026-12-10T20:36:43Z
updated: 2026-12-10T20:40:29Z
transitions:
  - to: cancelled
    at: 2026-12-10T20:40:29Z
    by: alex
tags: [client-elixir]
topics: [client-elixir, grpc, security]
touches: [design/tech/grpc-elixir.md, design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: planner
      seconds: 10
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 9
          output: 1643
          cache_read: 489805
          cache_write: 11209
          cost: 0.1184
    - kind: orchestrator
      seconds: 59
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 25
          output: 201
          cache_read: 752808
          cache_write: 141456
          cost: 0.5897
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: orchestrator
    at: 2026-12-10T20:38:48Z
  value: 12.5
  by: planner-S-0085
  at: 2026-12-10T20:38:57Z
forecast:
  duration: 15m
  delivery: 2026-12-10T22:14:00Z
  basis: "flai's 6m (65 s per unit of size 5 over 8 done remediation stories) raised to 15m for the Docker run of mix hex.audit and the close-out; third in the pull order behind S-0083 and S-0084."
  by: planner-S-0085
  at: 2026-12-10T20:38:21Z
---
# S-0085 The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record

## Goal

This story remediates [I-0054](../../../design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md), "The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0054 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0054 is closed with `flai issue close I-0054 --reason` saying what fixed it

## Tasks
- T-0306 Confirm with mix hex.audit that S-0076's upgrade removed both advisories, and record the run
- T-0307 Close I-0054 as fixed by S-0076

## Notes

### Planning

Proposed solution, since the issue names none: change no dependency. S-0076, accepted on 2026-12-09, already fixed the cause as I-0057, which records the same two advisories. `client-elixir/mix.lock` holds `cowlib` 2.23.0 and `grpc` and `grpc_core` 1.1.0, `client-elixir/mix.exs` floors `cowlib` at 2.22.0, and `design/tech/grpc-elixir.md` records both advisories. What is left is to run the audit again and close I-0054. TH-0117 recommends that the operator close the issue and cancel this story instead.

No test fits: the cause is an advisory on a locked version, which changes daily and needs the network. The constraints S-0076 left in `mix.exs` are the guard.

Tasks, in layers: T-0306 (the audit and its record), then T-0307 (close I-0054), which waits for the audit as its evidence.

Touches, by source (none was declared):

- `design/tech/grpc-elixir.md`: design, the issue names it, and its Known advisory section gives the date of the last audit run.
- `design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md`, `design/issues/summary.md`: layout, the files `flai issue close` writes.
- Left out: `client-elixir/mix.exs`, `client-elixir/mix.lock`, and what `flai touches suggest` lists from them and the design file by co-change (`client-elixir/README.md`, `design/tech/README.md`, and files under `client-elixir/lib` and `client-elixir/test`). S-0076 already changed what needed changing, and no document still names the old versions.
- No folder touch is kept.

No `after`: S-0076, whose output this story reads, is done and on main.

Forecast: 15m. `flai forecast` gives 6m (65 s per unit of size 5, over 8 done remediation stories in the small band). The audit runs in Docker and the close-out follows, so 6m is short. The delivery is the tool's 22:05 moved by the 9m added.

Cost of delay: 12.50 USD a week, as `flai cod` gives it, unadjusted: 5m of time lost per weekly cycle at 150 USD an hour. The orchestrator set the input, `time_lost_per_cycle` 5m, which TH-0117 recommended. It prices repeat triage of an open issue, not an exposure, which S-0076 removed.
- 2026-12-10T20:40:29Z: moved to cancelled: S-0076 already fixed I-0054
