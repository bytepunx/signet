---
id: T-0133
type: task
nature: improvement
title: Add a per-worktree lock helper for the Elixir scripts, with a test that runs it concurrently
status: done
parent: S-0034
owner: alex
created: 2026-12-06T08:31:41Z
updated: 2026-12-06T22:56:00Z
transitions:
  - to: ready
    at: 2026-12-06T22:53:23Z
    by: agent-S-0034
  - to: in-progress
    at: 2026-12-06T22:53:24Z
    by: agent-S-0034
  - to: done
    at: 2026-12-06T22:56:00Z
    by: agent-S-0034
stream: S-0034
tags: [scripts, client-elixir]
touches: [scripts/elixir-lock.sh, scripts/test-elixir-lock.sh, scripts/test.sh]
usage:
  source: log
  seconds: 156
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 2994
      cache_read: 815650
      cache_write: 15579
      cost: 0.1694
---
# T-0133 Add a per-worktree lock helper for the Elixir scripts, with a test that runs it concurrently

## Work

Write `scripts/elixir-lock.sh`, a POSIX `sh` file meant to be sourced (`. scripts/elixir-lock.sh`) that defines `elixir_lock_acquire` and `elixir_lock_release`.

- The lock is a directory made with `mkdir` at `.flai-cache/locks/client-elixir` under the repository root of the worktree it runs in, so two worktrees do not wait for each other. `.flai-cache/` is gitignored.
- The holder's pid is written to a file inside the lock. A waiter whose holder pid is no longer alive (`kill -0` fails) removes the stale lock and takes it.
- A waiter polls every second, prints one line saying whom it waits for, and gives up with a non-zero exit after `SIGNET_ELIXIR_LOCK_TIMEOUT` seconds (default 3600, longer than one run of about 17 minutes).
- `elixir_lock_acquire` installs an `EXIT`, `INT`, and `TERM` trap that releases the lock, so an interrupted run does not leave it behind.

Write `scripts/test-elixir-lock.sh`, in the style of `scripts/test-ensure-client-elixir-image.sh`, running in a temporary directory outside the worktree. It reproduces the race: start three background processes that each source the helper, acquire the lock, append `start` then `end` to a shared log with a short sleep between, and release. It passes only when the log never shows two `start` lines in a row. It also covers a stale lock whose pid is dead being taken over, and a timeout of 1 second ending non-zero while another process holds the lock.

Add the test to `scripts/test.sh` beside `ensure-client-elixir-image`, with the same failure reporting.

## Done when

- `scripts/test-elixir-lock.sh` passes, and fails when the helper's `mkdir` lock is replaced by no lock.
- `scripts/test.sh` runs the new test and names it in `failed` when it fails.
- `flai check --strict` and the markdown lint are clean.

## Notes
