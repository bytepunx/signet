---
id: T-0135
type: task
nature: improvement
title: Hold the lock for the whole run of the three Elixir scripts
status: done
parent: S-0034
owner: alex
created: 2026-12-06T08:31:45Z
updated: 2026-12-06T22:58:24Z
transitions:
  - to: ready
    at: 2026-12-06T22:56:00Z
    by: agent-S-0034
  - to: in-progress
    at: 2026-12-06T22:56:00Z
    by: agent-S-0034
  - to: done
    at: 2026-12-06T22:58:24Z
    by: agent-S-0034
stream: S-0034
tags: [scripts, client-elixir]
touches: [scripts/test-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/publish-client-elixir.sh, ".github/workflows/ci.yml"]
after: [T-0133]
usage:
  source: log
  seconds: 144
  estimated: true
  priced_by: estimate
  models:
    - model: claude-sonnet-5-5
      input: 22
      output: 139
      cache_read: 1249550
      cache_write: 20923
      cost: 0.4163
---
# T-0135 Hold the lock for the whole run of the three Elixir scripts

## Work

Waits for T-0133, whose `scripts/elixir-lock.sh` these scripts source.

In `scripts/test-client-elixir.sh`, `scripts/integration-client-elixir.sh`, and `scripts/publish-client-elixir.sh`, source `scripts/elixir-lock.sh` after the `cd` to the repository root and call `elixir_lock_acquire` before the first Docker command, so one run holds the lock from `buf generate` through `mix deps.get`, compile, and test, or publish. The lock is released by the helper's trap when the script ends, however it ends.

Keep each script's other behavior: its arguments, its echoed step lines, and its exit codes. Update each script's header comment to say that a second run in the same worktree waits for the first.

## Done when

- Each of the three scripts sources the helper and acquires the lock before any `docker run`.
- Two `scripts/test-client-elixir.sh` runs started together in one worktree run one after the other, and both pass.
- `flai test` on the three paths passes, `flai check --strict` and the markdown lint are clean.

## Notes
