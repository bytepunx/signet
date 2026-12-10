---
id: T-0310
type: task
nature: improvement
title: "Close I-0053 and record the same leak in the Go, TypeScript, and C# clients"
status: done
parent: S-0084
owner: alex
created: 2026-12-10T20:39:42Z
updated: 2026-12-10T21:44:36Z
transitions:
  - to: ready
    at: 2026-12-10T21:44:22Z
    by: agent-S-0084
  - to: in-progress
    at: 2026-12-10T21:44:22Z
    by: agent-S-0084
  - to: done
    at: 2026-12-10T21:44:36Z
    by: agent-S-0084
stream: S-0084
tags: [client-rust]
touches: [design/issues/I-0053-the-rust-client-s-wait-for-restart-leaves-its-bundle-watch-running-after-it.md, design/issues/summary.md]
after: [T-0308]
usage:
  source: log
  seconds: 14
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 10
      output: 3024
      cache_read: 657409
      cache_write: 27554
      cost: 0.2024
---
# T-0310 Close I-0053 and record the same leak in the Go, TypeScript, and C# clients

## Work

Waits for T-0308, because the close reason says what fixed the cause.

- Planning found by reading, not by a run, that three other clients leave the watch running the same way: `WaitForRestart` in `client-go/restart.go`, `waitForRestart` in `client-typescript/src/restart.ts`, and `WaitForRestartCoreAsync` in `client-csharp/Restart.cs`. Python closes its watch in a `finally`, and Elixir stops its watcher before it takes the lock.
- Check that this still holds, then record it as a new issue with `flai issue new` in the story's worktree, unless an open issue records it already. Do not fix those clients in this story.
- Close I-0053 in the worktree with `flai issue close I-0053 --reason`, naming the child token in `wait_for_restart_from`, the test that reproduces the cause, and the new issue for the other clients.

## Done when

- I-0053 is closed with that reason.
- An open issue records the leak in each of the three clients that still has it.
- `design/issues/summary.md` shows both.
- `flai check --strict` reports nothing on what the task changed, but for a note that no open story links the new issue.

## Notes
