---
id: S-0076
type: story
nature: remediation
title: mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record
status: done
owner: alex
created: 2026-12-09T04:27:00Z
updated: 2026-12-09T06:21:57Z
transitions:
  - to: ready
    at: 2026-12-09T05:16:26Z
    by: alex
  - to: in-progress
    at: 2026-12-09T05:16:29Z
    by: agent-S-0076
  - to: review
    at: 2026-12-09T05:30:38Z
    by: agent-S-0076
  - to: done
    at: 2026-12-09T06:21:57Z
    by: alex
tags: [client-elixir]
topics: [client-elixir, grpc]
touches: [client-elixir/mix.exs, client-elixir/mix.lock, client-elixir/lib/signet/workload/connection.ex, design/tech/grpc-elixir.md, client-elixir/README.md, client-elixir/lib/signet/workload/rotation.ex, client-elixir/test/support/fake_signet_server.ex, design/tech/README.md, design/issues/I-0057-mix-hex-audit-reports-two-high-advisories-on-the-elixir-client-s-grpc-core-and.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 855
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 1
      hand_edits: 3
      work: 62
  models:
    - model: claude-sonnet-5-5
      input: 140
      output: 30425
      cache_read: 10746007
      cache_write: 192605
      cost: 2.1496
  strategic:
    - kind: planner
      seconds: 61
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 58
          output: 11157
          cache_read: 2478312
          cache_write: 94521
          cost: 0.7776
    - kind: orchestrator
      seconds: 46
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 28
          output: 212
          cache_read: 764885
          cache_write: 136843
          cost: 0.5907
cost_of_delay:
  inputs:
    penalty_per_week: 25
    by: orchestrator
    at: 2026-12-09T04:42:31Z
  value: 25
  by: planner-S-0076
  at: 2026-12-09T04:56:02Z
forecast:
  duration: 1h30m
  delivery: 2026-12-09T08:03:00Z
  basis: "Its own forecast of 1h30m; 3rd in the pull order with an in-progress limit of 4, behind S-0073, S-0068 and S-0070."
  by: flai
  at: 2026-12-09T05:13:53Z
finalized:
  by: alex
  at: 2026-12-09T05:16:15Z
---
# S-0076 mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record

## Goal

This story remediates [I-0057](../../../design/issues/I-0057-mix-hex-audit-reports-two-high-advisories-on-the-elixir-client-s-grpc-core-and.md), "mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0057 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0057 is closed with `flai issue close I-0057 --reason` saying what fixed it

## Tasks
- T-0279 Raise grpc to 1.1, gun to 2.7, and floor cowlib at 2.22 in the Elixir client
- T-0282 Re-check the workload channel's reliance on grpc and gun against the new releases
- T-0285 Record the upgraded versions and the settled advisories in design/tech and the Elixir README

## Notes

### Planning

Proposed solution: upgrade, since fixed releases exist. Fixed versions, from osv.dev: EEF-CVE-2026-113431 (cowlib HPACK) is fixed in `cowlib` 2.22.0, and EEF-CVE-2026-43966 (the advisory design/tech records) is fixed there too. EEF-CVE-2026-121808 (the Erlpack codec) is fixed in `grpc_core` 1.1.0, which only `grpc` 1.1.0 requires, and `grpc` 1.1.0 asks for `gun ~> 2.7.0`. So the fix moves `grpc`, `gun`, and `cowlib` together, and `gun` 2.7 changes what `Signet.Workload.Connection` rests on, so the story re-checks every row of the reliance table in `design/tech/grpc-elixir.md`. Reachability is not the argument: the client uses the Protobuf codec, never Erlpack, but the audit flags the package either way.

Tasks, in layers: T-0279 (`mix.exs`, `mix.lock`); then T-0282 (the connection and its test); then T-0285 (docs), which reads T-0282's verdicts.

I-0054 is the same defect, and S-0078 remediates it. One of S-0076 and S-0078 should be cancelled; TH-0100 asks the operator. If S-0078 is cancelled, the story's close also closes I-0054 as a duplicate of I-0057.

Touches, by source:

- `client-elixir/mix.exs`, `client-elixir/mix.lock`: layout, the files where the three versions are pinned.
- `client-elixir/lib/signet/workload/connection.ex`, `client-elixir/test/signet/workload/connection_test.exs`: design, the reliance table in `design/tech/grpc-elixir.md` names them as what an upgrade of `grpc` or `gun` must re-check. They change only if a row of the table no longer holds.
- `design/tech/grpc-elixir.md`: design, its version table and `## Known advisory` name the old versions. `client-elixir/README.md`: co-change, `flai touches suggest` lists it, and its Dependencies table names `gun` 2.4.
- No folder touch is kept.

Figures: the forecast tool now gives 17m (125 s per unit of size 8, from 11 done remediation stories). I keep 1h30m: the Elixir suite runs in Docker at least three times, the S-0074 close-out took 7m, and `gun` 2.7 may change the connection. The cost of delay value is 25 USD a week, which `flai cod` gives from the operator's input `penalty_per_week` 25 (set on TH-0100); there is no revenue or time-lost input to add.
