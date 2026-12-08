---
id: T-0201
type: task
nature: remediation
title: Build the Rust test tier into a target directory per checkout, with a test that fails on a shared one
status: done
parent: S-0056
owner: alex
created: 2026-12-07T23:55:01Z
updated: 2026-12-08T02:49:58Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:52Z
    by: agent-S-0056
  - to: in-progress
    at: 2026-12-08T02:46:52Z
    by: agent-S-0056
  - to: done
    at: 2026-12-08T02:49:58Z
    by: agent-S-0056
stream: S-0056
tags: [testing, scripts, docker]
touches: [scripts/test-client-rust.sh, scripts/test-client-rust-mounts.sh, scripts/README.md, docs/contributors/index.md, design/system/release.md]
usage:
  source: log
  seconds: 186
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 15
      output: 4387
      cache_read: 888034
      cache_write: 27350
      cost: 0.2366
---
# T-0201 Build the Rust test tier into a target directory per checkout, with a test that fails on a shared one

## Work

First extend `scripts/test-client-rust-mounts.sh`, which runs offline against a fake `docker`: run the test script from two scratch trees and require a different `CARGO_TARGET_DIR` for each, and the same one for two runs of one tree. See it fail against the script as it is.

Then change `scripts/test-client-rust.sh` to build into `/target/<key>` of the volume `signet-client-rust-target`, the key taken from the checkout's absolute path with a POSIX tool such as `cksum`. A command passed to the script uses the same directory. Keep the volume outside `/app` (I-0017) and keep the registry volume shared. Say why in the script's header.

Update the documents in the same commit:

- `scripts/README.md`: the rows of both scripts.
- `docs/contributors/index.md`: each checkout has its own build directory, the first run in a worktree builds the dependencies afresh, and `docker volume rm signet-client-rust-target` reclaims the space, the old shared output included.
- `design/system/release.md`, under "Tests before review": the Rust tier never reads another checkout's build, because of I-0023.

If you choose another solution than the one in the story's Notes, change the touches and say why in `## Decisions`.

## Done when

- `scripts/test-client-rust-mounts.sh` passes, and its new check failed before the script changed.
- `scripts/test-client-rust.sh` passes with real Docker.
- The three documents say what the script now does.

## Notes
