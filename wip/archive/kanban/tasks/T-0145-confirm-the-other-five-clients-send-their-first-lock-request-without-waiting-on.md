---
id: T-0145
type: task
nature: research
title: Confirm the other five clients send their first lock request without waiting on signetd
status: done
parent: S-0038
owner: alex
created: 2026-12-06T21:41:25Z
updated: 2026-12-06T22:38:05Z
transitions:
  - to: ready
    at: 2026-12-06T22:15:31Z
    by: agent-S-0038
  - to: in-progress
    at: 2026-12-06T22:15:31Z
    by: agent-S-0038
  - to: done
    at: 2026-12-06T22:38:05Z
    by: agent-S-0038
stream: S-0038
tags: [restart-lock]
usage:
  source: log
  seconds: 1354
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 57
      output: 12017
      cache_read: 4360953
      cache_write: 63258
      cost: 0.763
---
# T-0145 Confirm the other five clients send their first lock request without waiting on signetd

## Work

The acceptance criterion covers every client, so check each one other than Rust before it is ticked. The planner's reading on 2026-12-06 found none of them waits for response headers before its first send:

| Client | Where | Why it does not wait |
|--------|-------|----------------------|
| Go | `client-go/restart.go`, `AcquireLock` and `acquireLock` | `AcquireRestartLock(ctx)` returns the stream, then `Send`, then the receive loop |
| Python | `client-python/src/signet_client/restart.py`, `_acquire_lock_on_stream` | the stub call returns at once, and `send` queues the request |
| TypeScript | `client-typescript/src/restart.ts`, `acquireLock` and `acquireLockWithStream` | the call is not awaited, then `send`, then the receive loop |
| C# | `client-csharp/Restart.cs` and `client-csharp/Lock.cs`, `AcquireAsync` | the duplex call is returned, not awaited, then `SendAsync`, then the receive loop |
| Elixir | `client-elixir/lib/signet/restart/streams.ex` and `lock.ex` | the gun adapter of `grpc` 1.0.5 opens the stream with `:gun.post` and returns without waiting |

Read each again on the story's branch, since S-0036 changes several of these files. Change no code here. If one of them does wait, add a task that fixes it with a test.

Waits for no task: it changes no file.

## Done when

- The story's narrative records, for each of the five clients, the call it makes and why it cannot wait on signetd before its first request.
- Any client found to wait has a task of its own.

## Notes
