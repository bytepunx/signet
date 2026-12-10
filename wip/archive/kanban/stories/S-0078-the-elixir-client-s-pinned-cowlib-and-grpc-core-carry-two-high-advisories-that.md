---
id: S-0078
type: story
nature: remediation
title: The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record
status: cancelled
owner: alex
created: 2026-12-09T04:40:01Z
updated: 2026-12-09T09:27:50Z
transitions:
  - to: ready
    at: 2026-12-09T05:16:54Z
    by: alex
  - to: in-progress
    at: 2026-12-09T05:16:58Z
    by: agent-S-0078
  - to: cancelled
    at: 2026-12-09T09:27:50Z
    by: alex
blocked:
  - from: 2026-12-09T05:17:13Z
    until: 2026-12-09T05:29:47Z
    reason: awaiting the operator on TH-0098
  - from: 2026-12-09T05:30:20Z
    until: 2026-12-09T09:27:50Z
    reason: "awaiting the operator on TH-0098: cancel S-0078 as a duplicate of S-0076, or keep it"
tags: [client-elixir]
topics: [client-elixir, grpc, security]
touches: [client-elixir/mix.lock, client-elixir/mix.exs, client-elixir/README.md, design/tech/grpc-elixir.md, design/tech/README.md, design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 37
  priced_by: harness
  turns:
    - day: 2026-12-09
      work: 14
  models:
    - model: claude-sonnet-5-5
      input: 44
      output: 4915
      cache_read: 904564
      cache_write: 112438
      cost: 0.5894
  strategic:
    - kind: planner
      seconds: 98
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 136
          output: 15305
          cache_read: 5317489
          cache_write: 288492
          cost: 1.4213
    - kind: orchestrator
      seconds: 18
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 11
          output: 72
          cache_read: 236191
          cache_write: 59446
          cost: 0.1939
forecast:
  duration: 2h
  delivery: 2026-12-09T09:04:00Z
  basis: "Its own forecast of 2h; 5th in the pull order with an in-progress limit of 4, behind S-0073, S-0068, S-0070, S-0076 and S-0077."
  by: flai
  at: 2026-12-09T05:13:53Z
finalized:
  by: alex
  at: 2026-12-09T05:16:33Z
---
# S-0078 The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record

## Goal

This story remediates [I-0054](../../../design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md), "The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0054 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0054 is closed with `flai issue close I-0054 --reason` saying what fixed it

## Tasks
- T-0280 Move the locked cowlib, grpc, and grpc_core to releases that fix the two advisories, or record why the paths are unreachable
- T-0283 Record the two advisories and the new versions in design/tech and the Elixir client's README
- T-0287 Close I-0054 with what fixed it

## Notes

### Planning

Proposed fix, since the issue names no fix: move the locked packages to releases that carry the fixes, and record in `design/tech/grpc-elixir.md` what each advisory is, which release fixed it, and, for what stays unfixed, why its path is not reachable from this client. hex.pm lists newer releases of every package involved: `cowlib` 2.22.0 and 2.23.0 (the lock has 2.21.0), `grpc` and `grpc_core` 1.0.6 and 1.1.0 (the lock has 1.0.5), and `gun` up to 2.9.0 (the lock has 2.4.1). Whether any of them fixes CVE-2026-113431 and CVE-2026-121808 is not known: T-0280 reads the advisories and runs `mix hex.audit` after each step. The first step is `mix deps.update cowlib grpc grpc_core` inside the existing `~> 1.0.5` and `~> 2.4.0` constraints, which needs only `mix.lock`; `mix.exs` changes only if the fix is in `grpc` 1.1.0 or needs a `gun` newer than the `~> 2.4.0` that `grpc` allows. If no release fixes it, the story records the reachability instead and leaves the issue open with a revisit date.

A test that reproduces the cause does not fit: the cause is an advisory on a locked version, and `mix hex.audit` is its check. T-0280 runs it before and after and writes both outputs in its Notes. The test tier does not run the audit, so a future advisory fails nothing; making it a tier is a policy choice, asked on the plan's thread, not built here.

S-0076 remediates I-0057, which records the same two advisories from S-0072's run, so the two stories duplicate each other. The plan's thread proposes keeping one.

Touches, where each came from:

- Declared: none. `flai touches suggest S-0078` needs a path; the paths below come from the design and layout.
- Layout: `client-elixir/mix.lock` holds the pins and `client-elixir/mix.exs` holds the constraints. `client-elixir/README.md` § Dependencies has the paragraph on the earlier advisory.
- Design: `design/tech/grpc-elixir.md` holds the versions and the "Known advisory" section; `design/tech/README.md` lists the versions in its index row.
- Issue files: `flai issue close` writes I-0054 and `design/issues/summary.md`.
- Test files: none named. If the upgrade breaks one of `client-elixir/test/signet/workload/connection_test.exs` or its neighbours, the close-out widens the touches; the "Relied on" table of `design/tech/grpc-elixir.md` says what to recheck.
- No folder touch is kept.

No `after`. The story reads no output of another story.

Forecast: flai gives 2 minutes (median 59 s per unit of size over 7 done remediation stories, size 2, 0 touches). Seven touches, a Docker run of the Elixir suite, and the recheck of the relied-on table make it about 2h: 45 minutes to find and apply the fixed releases and audit, 30 minutes for the suite and any breakage, 30 minutes for the documents, 15 for closing the issue. The delivery is a guess within the pull order.

Cost of delay: not set. `flai cod S-0078` refuses a story with no inputs, and the inputs are the operator's. They are asked for on the plan's thread, with a recommendation.
- 2026-12-09T09:27:50Z: moved to cancelled: duplicate work of S-0076
