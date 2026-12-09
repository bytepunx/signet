---
id: S-0074
type: story
nature: remediation
title: A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry
status: done
owner: alex
created: 2026-12-09T00:36:54Z
updated: 2026-12-09T04:40:00Z
transitions:
  - to: ready
    at: 2026-12-09T01:11:04Z
    by: alex
  - to: in-progress
    at: 2026-12-09T01:11:11Z
    by: agent-S-0074
  - to: review
    at: 2026-12-09T01:44:57Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T04:40:00Z
    by: alex
tags: [server]
topics: [bundle, restart-lock]
touches: [proto/proto/signet/v1/secrets.proto, server/gen/signet/v1/secrets.pb.go, server/gen/signet/v1/secrets_grpc.pb.go, server/internal/api/secrets.go, server/internal/api/revision.go, server/internal/api/revision_test.go, server/internal/api/secrets_test.go, server/internal/server/expiry_test.go, client-go/restart.go, client-go/restart_test.go, client-go/gen/signet/v1/secrets.pb.go, client-go/gen/signet/v1/secrets_grpc.pb.go, client-go/README.md, client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/src/gen/signet/v1/secrets.ts, client-typescript/README.md, client-python/src/signet_client/restart.py, client-python/tests/test_watch.py, client-python/tests/fakes.py, client-python/tests/test_grpc_adapters.py, client-python/README.md, client-rust/src/restart.rs, client-rust/README.md, client-csharp/Watch.cs, client-csharp/SignetClient.Tests/WatchTests.cs, client-csharp/SignetClient.Tests/Fakes/FakeWatchStream.cs, client-csharp/README.md, client-elixir/lib/signet/restart/watcher.ex, client-elixir/lib/signet/restart/streams.ex, client-elixir/test/signet/restart/watcher_test.exs, client-elixir/test/support/fake_restart_streams.ex, client-elixir/README.md, docs/users/index.md, server/docs/configuration.md, design/adrs/README.md, design/issues/I-0048-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md, design/issues/summary.md, design/adrs/0006-signet-sends-a-bundle-s-revision-when-a-watch-opens-and-with-each-change-and-a.md, design/system/overview.md, design/issues/I-0052-a-bundle-change-made-between-a-service-s-first-fetch-and-the-first-open-of-its.md, design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md, design/issues/I-0056-wait-for-events-ends-a-story-s-agent-while-its-close-out-and-kluster-deploy-are.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1378
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 4
      work: 67
  models:
    - model: claude-sonnet-5-5
      input: 268
      output: 99492
      cache_read: 28521311
      cache_write: 468582
      cost: 5.4954
  strategic:
    - kind: planner
      seconds: 66
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 44
          output: 6872
          cache_read: 3725085
          cache_write: 39000
          cost: 0.7426
    - kind: orchestrator
      seconds: 101
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 33
          output: 299
          cache_read: 1161584
          cache_write: 216057
          cost: 0.8927
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1h
    by: orchestrator
    at: 2026-12-09T00:48:14Z
  value: 150
  by: planner-S-0074
  at: 2026-12-09T00:48:28Z
forecast:
  duration: 1h
  delivery: 2026-12-09T03:11:00Z
  basis: "Its own forecast of 1h; 7th in the pull order with an in-progress limit of 4, behind S-0068, S-0069, S-0070, S-0071, S-0072 and S-0073."
  by: flai
  at: 2026-12-09T01:10:31Z
finalized:
  by: alex
  at: 2026-12-09T01:11:01Z
---
# S-0074 A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry

## Goal

This story remediates [I-0048](../../../design/issues/I-0048-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md), "A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0048 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0048 is closed with `flai issue close I-0048 --reason` saying what fixed it

## Tasks
- T-0263 Add the bundle watch's opening event and revision to the schema, and record the decision
- T-0264 Send the bundle's revision when a watch opens and with each change
- T-0265 Report a change made while the Go client's watch was closed
- T-0266 Report a change made while the TypeScript client's watch was closed
- T-0267 Report a change made while the Python client's watch was closed
- T-0268 Report a change made while the Rust client's watch was closed
- T-0269 Report a change made while the C# client's watch was closed
- T-0270 Report a change made while the Elixir client's watch was closed
- T-0271 Tell users that a change made while a watch was closed is now reported
- T-0272 Close I-0048 with what fixed it

## Notes

### Planning

Proposed solution: the server sends the bundle's revision when a watch opens and with each change, and each client signals a change when the revision on reopening differs from the one it last saw. The plan's thread, TH-0095, holds the reasons and the alternatives.

Touches. The story declared none.

| Source | Paths |
|--------|-------|
| Design: I-0048 names them | `server/internal/api/secrets.go`, `client-go/restart.go`, `client-typescript/src/restart.ts` |
| Design: the criteria, and the documents that describe the gap | the I-0048 file, `design/issues/summary.md`, `design/adrs/README.md`, `docs/users/index.md`, `server/docs/configuration.md` |
| Co-change (`flai touches suggest`) | `server/internal/api/secrets_test.go`, `client-go/restart_test.go`, `client-go/README.md`, `client-typescript/README.md` |
| Layout | the schema, the committed stubs, `server/internal/api/revision.go` and its test (new), `server/internal/server/expiry_test.go`, and the watch source, tests, fakes, and README of the Python, Rust, C#, Elixir, and TypeScript clients |

No folder touch is kept. The new ADR's file is not named yet; closing T-0263 widens the touches to it.

Tags and topics. `server` is the tag because the fix starts there; flai asks for one delivery component. The nature is `remediation`, so each other component changed gets a patch too.

`after`. None. The story reads no output of another open story. S-0069, S-0071, S-0072, and S-0073 change some of the same files; the trial merge judges that.

Forecast. 1h. `flai forecast` gives 51m. It is raised by 9m because six client languages each build and test in their own toolchain. Delivery is flai's latest, 02:32Z, moved by the same 9m.

Cost of delay. 150 USD a week, as `flai cod` gives it and unadjusted: 1h lost per weekly cycle at 150 USD an hour. The orchestrator set the input of 1h, the one TH-0095 recommends.
