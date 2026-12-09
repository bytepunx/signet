---
id: S-0077
type: story
nature: remediation
title: A bundle change made between a service's first fetch and the first open of its watch is never reported
status: done
owner: alex
created: 2026-12-09T04:40:01Z
updated: 2026-12-09T06:12:07Z
transitions:
  - to: ready
    at: 2026-12-09T05:16:42Z
    by: alex
  - to: in-progress
    at: 2026-12-09T05:16:45Z
    by: agent-S-0077
  - to: review
    at: 2026-12-09T05:43:18Z
    by: agent-S-0077
  - to: done
    at: 2026-12-09T06:12:07Z
    by: alex
tags: [server]
topics: [bundle, restart-lock]
touches: [proto/proto/signet/v1/secrets.proto, design/adrs/README.md, design/system/overview.md, server/gen/signet/v1/secrets.pb.go, server/internal/api/secrets.go, server/internal/api/revision_test.go, client-go/restart.go, client-go/restart_test.go, client-go/gen/signet/v1/secrets.pb.go, client-go/README.md, client-go/examples/restart-on-change/main.go, client-go/examples/echo/main.go, client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/src/gen/signet/v1/secrets.ts, client-typescript/README.md, client-python/src/signet_client/restart.py, client-python/tests/test_watch.py, client-python/tests/test_wait_for_restart.py, client-python/README.md, client-python/examples/restart_on_change/main.py, client-python/examples/echo/main.py, client-rust/src/restart.rs, client-rust/src/lib.rs, client-rust/README.md, client-rust/examples/restart_on_change.rs, client-rust/examples/echo.rs, client-csharp/Watch.cs, client-csharp/Restart.cs, client-csharp/SignetClient.Tests/WatchTests.cs, client-csharp/README.md, client-csharp/examples/echo/Program.cs, client-elixir/lib/signet/restart.ex, client-elixir/lib/signet/restart/watcher.ex, client-elixir/test/signet/restart/watcher_test.exs, client-elixir/test/signet/restart_test.exs, client-elixir/README.md, client-elixir/examples/restart_on_change.exs, docs/users/index.md, server/docs/configuration.md, design/issues/I-0052-a-bundle-change-made-between-a-service-s-first-fetch-and-the-first-open-of-its.md, design/issues/summary.md, design/adrs/0011-getservicebundle-returns-the-bundle-s-revision-and-a-caller-hands-it-to-the.md, design/issues/I-0058-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1598
  priced_by: harness
  empty_wakes: 9
  turns:
    - day: 2026-12-09
      ceremony: 2
      empty_wakes: 9
      hand_edits: 1
      work: 88
  models:
    - model: claude-sonnet-5-5
      input: 360
      output: 71969
      cache_read: 19574107
      cache_write: 479664
      cost: 4.1598
  strategic:
    - kind: planner
      seconds: 17
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 5
          output: 1797
          cache_read: 278672
          cache_write: 10256
          cost: 0.0869
    - kind: orchestrator
      seconds: 26
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 19
          output: 132
          cache_read: 440797
          cache_write: 144640
          cost: 0.3839
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1h
    by: orchestrator
    at: 2026-12-09T04:44:00Z
forecast:
  duration: 1h
  delivery: 2026-12-09T09:40:00Z
  basis: "Its own forecast of 1h; 4th in the pull order with an in-progress limit of 4, behind S-0073, S-0068, S-0070 and S-0076."
  by: flai
  at: 2026-12-09T05:13:53Z
finalized:
  by: alex
  at: 2026-12-09T05:16:30Z
---
# S-0077 A bundle change made between a service's first fetch and the first open of its watch is never reported

## Goal

This story remediates [I-0052](../../../design/issues/I-0052-a-bundle-change-made-between-a-service-s-first-fetch-and-the-first-open-of-its.md), "A bundle change made between a service's first fetch and the first open of its watch is never reported". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0052 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0052 is closed with `flai issue close I-0052 --reason` saying what fixed it

## Tasks
- T-0284 Add the revision to the bundle fetch's response, and record the decision
- T-0288 Return the bundle's revision from GetServiceBundle
- T-0289 Let the Go client's watch start from the revision of a fetch
- T-0290 Let the TypeScript client's watch start from the revision of a fetch
- T-0291 Let the Python client's watch start from the revision of a fetch
- T-0292 Let the Rust client's watch start from the revision of a fetch
- T-0293 Let the C# client's watch start from the revision of a fetch
- T-0294 Let the Elixir client's watch start from the revision of a fetch
- T-0295 Tell users how a fetch's revision closes the gap before the first watch
- T-0296 Close I-0052 with what fixed it

## Notes

### Planning

Proposed solution: `GetServiceBundle` returns the bundle's revision, computed from the config document and secret rows the call already read, with the same function the watch uses. The caller hands that revision to the watch it starts, and the watch begins with it as the last revision it saw, so its first `CURRENT` signals a change when the revision differs. A watch started with no revision signals nothing on its first open, as ADR-0006 has it. The plan's thread has the reasons and the alternatives.

Touches. The story declared none.

| Source | Paths |
|--------|-------|
| Design: I-0052 and ADR-0006 name the gap, the field, and the revision code | `proto/proto/signet/v1/secrets.proto`, `server/internal/api/secrets.go`, `server/internal/api/revision.go`, `design/system/overview.md`, `design/adrs/README.md` |
| Layout: the watch source, tests, committed stubs, README, and examples that fetch then wait, in each client | the `client-*` paths, as S-0074 changed them, plus the examples that call `wait_for_restart` |
| Layout: the documents that list this gap as not covered | `docs/users/index.md`, `server/docs/configuration.md` |
| Declared by the closing steps | I-0052's file and `design/issues/summary.md` |

`flai touches suggest` needs a path to start from and the story declared none, so the list comes from S-0074's touches, which changed the same files. No folder touch is kept. The new ADR's file is not named yet; closing T-0284 widens the touches to it.

Tags and topics. `server` is the tag because the fix starts there; flai asks for one delivery component. The topics are those of S-0074. The nature is `remediation`, so each other component changed gets a patch too, and no existing signature changes: Go and C# take an optional argument, Python a keyword, Elixir an option, TypeScript an option, and Rust gets `_from` functions beside the old ones.

`after`. None. The story reads S-0074's revision, which is on main and accepted, so nothing open. S-0073, S-0075, and others change some of the same client files and READMEs; the trial merge judges that.

Forecast. 1h. `flai forecast` gives 1h2m for 46 touches. S-0074 had the same shape and took about 33m to review, with a 7m close-out. Rounded to 1h; delivery is flai's latest, 10:07Z, moved 2m earlier.

Cost of delay. The story has no inputs and no epic, so `flai cod` cannot work out a value. The plan's thread asks for the input, recommending the one S-0074 had.
