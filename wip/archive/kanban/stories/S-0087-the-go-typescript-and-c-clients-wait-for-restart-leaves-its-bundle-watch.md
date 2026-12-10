---
id: S-0087
type: story
nature: remediation
title: "The Go, TypeScript, and C# clients' wait for restart leaves its bundle watch running after it returns"
status: done
owner: alex
created: 2026-12-10T21:51:07Z
updated: 2026-12-10T23:14:44Z
transitions:
  - to: ready
    at: 2026-12-10T22:06:45Z
    by: alex
  - to: in-progress
    at: 2026-12-10T22:06:49Z
    by: agent-S-0087
  - to: review
    at: 2026-12-10T22:16:12Z
    by: agent-S-0087
  - to: done
    at: 2026-12-10T23:14:44Z
    by: alex
tags: [client-go, client-typescript, client-csharp]
topics: [restart-lock]
touches: [client-go/restart.go, client-go/restart_test.go, client-go/README.md, client-typescript/src/restart.ts, client-typescript/src/restart.test.ts, client-typescript/README.md, client-csharp/Restart.cs, client-csharp/SignetClient.Tests/WatchTests.cs, client-csharp/README.md, design/issues/I-0062-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 568
  priced_by: harness
  turns:
    - day: 2026-12-10
      ceremony: 1
      work: 21
  models:
    - model: claude-sonnet-5-5
      input: 98
      output: 34931
      cache_read: 5296826
      cache_write: 231038
      cost: 1.66
  strategic:
    - kind: planner
      seconds: 87
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 35
          output: 12634
          cache_read: 1896398
          cache_write: 86526
          cost: 0.6622
    - kind: orchestrator
      seconds: 50
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 35
          output: 270
          cache_read: 991580
          cache_write: 169320
          cost: 0.7609
cost_of_delay:
  inputs:
    time_lost_per_cycle: 6m
    by: orchestrator
    at: 2026-12-10T21:55:22Z
  value: 15
  by: planner-S-0087
  at: 2026-12-10T21:55:32Z
forecast:
  duration: 20m
  delivery: 2026-12-10T23:05:00Z
  basis: "Raised from flai's 15m (69 s per unit, size 13) to 20m: S-0084 fixed the same leak in one client in 6m of agent work, and this fixes it in three, each with its own toolchain and a new fake."
  by: planner-S-0087
  at: 2026-12-10T21:54:31Z
finalized:
  by: alex
  at: 2026-12-10T22:06:42Z
---
# S-0087 The Go, TypeScript, and C# clients' wait for restart leaves its bundle watch running after it returns

## Goal

This story remediates [I-0062](../../../design/issues/I-0062-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md), "The Go, TypeScript, and C# clients' wait for restart leaves its bundle watch running after it returns". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0062 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0062 is closed with `flai issue close I-0062 --reason` saying what fixed it

## Tasks
- T-0314 Stop the Go client's bundle watch when WaitForRestart returns
- T-0316 Stop the TypeScript client's bundle watch when waitForRestart returns
- T-0317 Stop the C# client's bundle watch when WaitForRestartAsync returns
- T-0318 Close I-0062 with what fixed it

## Notes

### Planning

**Proposed fix.** In each of the three clients, the wait for restart gives its watch a cancel of its own, tied to the caller's, and cancels it on every way out. The lock request keeps the caller's cancel. The watch functions stay as they are. This is the shape S-0084 used in Rust (D-0078). Each client gets a test that sees its watch cancelled.

**Touches.** No touch was declared before planning, and no folder touch is kept.

| Path | Source |
|------|--------|
| `client-go/restart.go` | design: I-0062, D-0078 |
| `client-typescript/src/restart.ts` | design: I-0062, D-0078 |
| `client-csharp/Restart.cs` | design: I-0062, D-0078 |
| `client-go/restart_test.go` | co-change (45%) |
| `client-typescript/src/restart.test.ts` | co-change (36%) |
| `client-csharp/SignetClient.Tests/WatchTests.cs` | co-change (18%) and layout |
| `client-go/README.md` | co-change (36%) |
| `client-typescript/README.md` | co-change (36%) |
| `client-csharp/README.md` | co-change (18%) |
| `design/issues/I-0062-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md` | layout: the second criterion closes it |
| `design/issues/summary.md` | layout: closing an issue rewrites it |

Left out of what co-change listed: `client-csharp/Watch.cs`, because the watch function does not change; the generated stubs and the examples, because no API changes.

**Forecast: 20m**, delivery 2026-12-10T23:00:00Z by flai, moved to 23:05 with the longer duration. flai gave 15m. Raised because S-0084 took 6m of agent work for the same fix in one client, and the Go and C# tests each need a fake that does not exist yet.

**Cost of delay: 15.00 USD a week**, as `flai cod` works it out from the input of 6m of time lost a cycle, at 150 USD an hour and one cycle a week. The orchestrator set the input on 2026-12-10, as TH-0121 recommended. Not adjusted.

**Order.** No `after`: this story reads no other open story's output.
