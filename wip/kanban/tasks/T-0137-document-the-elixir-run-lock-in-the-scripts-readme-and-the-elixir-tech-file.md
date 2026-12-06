---
id: T-0137
type: task
nature: improvement
title: Document the Elixir run lock in the scripts README and the Elixir tech file
status: done
parent: S-0034
owner: alex
created: 2026-12-06T08:31:49Z
updated: 2026-12-06T22:58:56Z
transitions:
  - to: ready
    at: 2026-12-06T22:58:29Z
    by: agent-S-0034
  - to: in-progress
    at: 2026-12-06T22:58:29Z
    by: agent-S-0034
  - to: done
    at: 2026-12-06T22:58:56Z
    by: agent-S-0034
stream: S-0034
tags: [scripts, client-elixir, docs]
touches: [scripts/README.md, design/tech/elixir.md]
after: [T-0133]
usage:
  source: log
  seconds: 27
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 10
      output: 2251
      cache_read: 613264
      cache_write: 11713
      cost: 0.1274
---
# T-0137 Document the Elixir run lock in the scripts README and the Elixir tech file

## Work

Waits for T-0133, whose helper and test it describes.

In `scripts/README.md`, add rows for `elixir-lock.sh` and `test-elixir-lock.sh`, and say in the rows of `test-client-elixir.sh`, `integration-client-elixir.sh`, and `publish-client-elixir.sh` that a second run in the same worktree waits for the first. Name `SIGNET_ELIXIR_LOCK_TIMEOUT` and the lock's place, `.flai-cache/locks/client-elixir`.

In `design/tech/elixir.md`, add a short paragraph under how the client is built and tested saying that `deps/`, `_build/`, and `lib/gen/` live on the host, that runs in one worktree are serialized by the lock so concurrent `flai test` runs cannot corrupt them, and what to do when a run is killed (the lock's pid check takes it over; removing `client-elixir/deps` and `_build` is no longer needed). Bump `updated` in the tech file's front matter.

## Done when

- Both files describe the lock, its timeout setting, and its place.
- `flai check --strict` and the markdown lint are clean.

## Notes
