---
id: S-0036
type: story
nature: remediation
title: holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves
status: done
parent: E-0004
owner: alex
created: 2026-11-29T08:13:00Z
updated: 2026-12-06T22:20:31Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:02Z
    by: alex
  - to: in-progress
    at: 2026-12-06T08:31:18Z
    by: agent-S-0036
  - to: review
    at: 2026-12-06T09:06:39Z
    by: agent-S-0036
  - to: in-progress
    at: 2026-12-06T09:08:15Z
    by: flai
  - to: review
    at: 2026-12-06T22:15:15Z
    by: agent-S-0036
  - to: done
    at: 2026-12-06T22:20:31Z
    by: alex
blocked:
  - from: 2026-12-06T09:08:46Z
    until: 2026-12-06T21:18:07Z
    reason: awaiting the operator on TH-0044
tags: [server]
topics: [restart-lock]
touches: [server/internal/api/locks.go, server/internal/api/locks_test.go, server/docs/restart-lock.md, client-go/restart.go, client-go/restart_test.go, client-go/README.md, client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/README.md, client-python/src/signet_client/restart.py, client-python/tests/fakes.py, client-python/tests/test_lock.py, client-python/tests/test_grpc_adapters.py, client-python/README.md, client-csharp/Lock.cs, client-csharp/SignetClient.Tests/Fakes/FakeLockStream.cs, client-csharp/SignetClient.Tests/LockTests.cs, client-csharp/README.md, design/issues/I-0018-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md, design/issues/summary.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 3731
  priced_by: harness
  turns:
    - day: 2026-12-06
      ceremony: 4
      work: 233
  models:
    - model: claude-sonnet-5-5
      input: 576
      output: 71757
      cache_read: 53905424
      cache_write: 897256
      cost: 9.0564
  strategic:
    - kind: planner
      seconds: 23
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 15
          output: 7180
          cache_read: 932764
          cache_write: 41331
          cost: 0.3304
    - kind: orchestrator
      seconds: 59
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 40
          output: 340
          cache_read: 1157021
          cache_write: 210091
          cost: 0.9375
cost_of_delay:
  inputs:
    time_lost_per_cycle: 30m
    by: flai
    at: 2026-11-29T08:13:00Z
  value: 75
  by: planner-S-0036
  at: 2026-11-29T13:36:32Z
forecast:
  duration: 45m
  delivery: 2026-11-29T14:45:00Z
  basis: "Raised from flai's 18m median (48 s per unit over 4 done remediation stories) to 45m for six tasks across the server and four clients, each client in its own toolchain with a new test; delivery assumes the ten drafts ahead are finalized and pulled at once."
  by: planner-S-0036
  at: 2026-11-29T13:36:32Z
finalized:
  by: alex
  at: 2026-12-06T08:31:00Z
---
# S-0036 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves

## Goal

This story remediates [I-0018](../../../design/issues/I-0018-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md), "holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0018 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0018 is closed with `flai issue close I-0018 --reason` saying what fixed it

## Tasks
- T-0112 End the restart-lock stream in signetd when the client half-closes, held or queued
- T-0115 Bound the Go client's lock release against a server that never ends the stream
- T-0116 Bound the TypeScript client's lock release and cancel the call when a queued acquire is aborted
- T-0117 Bound the Python client's lock release against a server that never ends the stream
- T-0118 Bound the C# client's lock release against a server that never ends the stream
- T-0119 Close I-0018 with what fixed it

## Notes

Cost of delay inputs set by flai from I-0018. time_lost_per_cycle 30m carried over from I-0018's Impact section. Its Impact time_lost_per_cycle was taken rather than the 30m derived from its cost and count.

### Planning

Planned 2026-11-29.

Proposed solution, from I-0018 and the code:

- signetd ends the stream when `Recv` returns `io.EOF`, both while the lock is held and while the caller is queued. A queued waiter that half-closes is otherwise still granted the lock later.
- The Go, TypeScript, Python, and C# clients wait a short grace after closing their send side, then cancel the call, so that they do not hang against a server without the fix. Rust and Elixir do not wait for the server, so they get no change.

Where each touch came from (none was declared before planning):

| Touch | From |
|-------|------|
| `server/internal/api/locks.go`, `client-go/restart.go`, `client-typescript/src/restart.ts` | design: I-0018 names them |
| `server/internal/api/locks_test.go`, `client-go/restart_test.go`, `client-typescript/src/restart.test.ts` | layout: the tests beside them |
| `client-python/src/signet_client/restart.py`, `client-csharp/Lock.cs` | layout: the code read shows the same unbounded wait |
| `client-python/tests/fakes.py`, `client-python/tests/test_lock.py`, `client-python/tests/test_grpc_adapters.py`, `client-csharp/SignetClient.Tests/Fakes/FakeLockStream.cs`, `client-csharp/SignetClient.Tests/LockTests.cs` | layout: the fakes and tests of that code |
| `server/docs/restart-lock.md` and the `README.md` of `client-go`, `client-typescript`, `client-python`, `client-csharp` | layout: the documents that describe release |
| `design/issues/I-0018-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md`, `design/issues/summary.md` | design: the second criterion closes the issue |

- No folder touch.
- `flai touches suggest` had no declared touch to start from. Seeded with the server, Go, and TypeScript lock files it listed `server/cmd` files, `server/buf.gen.yaml`, and the Go restart example, each from 2 of 5 commits. None bears on the lock stream, so none is taken.
- The `.proto` comments stay: "closing the stream releases it" becomes true, and `server/gen` is committed.

Tag `server`: the cause is there, and flai needs one delivered component. Each other component touched gets a patch of its own, which a remediation gives it in any case.

Topic `restart-lock`, as digest entry D-0010 uses it.

No story in `after`: this story reads no other story's output.

Forecast: 45m, delivery 2026-11-29T14:45:00Z. flai gave 18m and 2026-11-29T14:05:00Z, from 48 s per unit of size over 4 done remediation stories. Raised because the work spans the server and four clients in four toolchains, each with a new test. The delivery is moved by about the same difference, and assumes the ten drafts ahead in the pull order are finalized and pulled at once.

Cost of delay: 75.00 USD a week, as `flai cod` gives it: 30m of time lost per 168h cycle at 150 USD an hour (`planning.hour_rate`). Not adjusted. The story's own input is used, not E-0004's 2h.
- 2026-12-06T09:08:15Z: moved to in-progress: flai serve's kluster deploy of S-0036 failed at the deploy step, at commit d9b8d2494a51
