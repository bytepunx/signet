---
id: T-0297
type: task
nature: remediation
title: Give the connection test's short SVIDs a 12 s life and its waits room for it
status: done
parent: S-0080
owner: alex
created: 2026-12-09T06:13:55Z
updated: 2026-12-09T09:34:22Z
transitions:
  - to: ready
    at: 2026-12-09T09:28:36Z
    by: agent-S-0080
  - to: in-progress
    at: 2026-12-09T09:28:36Z
    by: agent-S-0080
  - to: done
    at: 2026-12-09T09:34:22Z
    by: agent-S-0080
stream: S-0080
tags: [client-elixir]
touches: [client-elixir/test/signet/workload/connection_test.exs]
usage:
  source: log
  seconds: 346
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 19
      output: 1860
      cache_read: 1104289
      cache_write: 64448
      cost: 0.3869
---
# T-0297 Give the connection test's short SVIDs a 12 s life and its waits room for it

## Work

In `client-elixir/test/signet/workload/connection_test.exs`:

- Raise `@short` from 6 to 12 and update the comment above it, which says the SVID is closed a second ahead of its expiry: say now that the life must outlast a connect on a loaded host, with 11 s before the close.
- Raise the three `assert_receive ..., 15_000` waits (the close ahead of expiry, the bundle watch opened again, the restart lock lost) to 25_000, so they outlast the 11 s to the close.
- Leave `lib/` alone: the client's one-second margin is right; only the test's window was too narrow.

Then run the file alone with `mix test test/signet/workload/connection_test.exs` in `client-elixir`, and again while the host is loaded: start several `mix test` runs of the client-elixir suite at once, and keep the number of passing runs. Write both results in the task's Notes.

## Done when

- `@short` is 12, its comment is true, and the three waits are 25_000 ms.
- The file passes alone and passes in each of the loaded runs, which the Notes record.
- `flai check --strict` is clean.

## Notes

- Changed `@short` 6 to 12, its comment, and the three `assert_receive` waits 15_000 to 25_000 in `client-elixir/test/signet/workload/connection_test.exs`; `lib/` is untouched.
- Alone: the file passed (`flai test`, 1m43s, 1 run).
- Under load: `scripts/elixir-lock.sh` serializes Elixir runs in one worktree, so several `mix test` runs could not start at once. Instead 48 busy loops ran on the 24-CPU host (load average above 60) while the file ran 3 times: 3 of 3 passed (1m11s, 1m11s, 1m13s). The loops were stopped afterwards.
