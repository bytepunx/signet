---
id: T-0162
type: task
nature: remediation
title: Keep the server test's build output out of the checkout, with a fake-docker test of it
status: done
parent: S-0043
owner: alex
created: 2026-12-07T02:11:34Z
updated: 2026-12-07T19:17:33Z
transitions:
  - to: ready
    at: 2026-12-07T19:12:51Z
    by: agent-S-0043
  - to: in-progress
    at: 2026-12-07T19:12:51Z
    by: agent-S-0043
  - to: done
    at: 2026-12-07T19:17:33Z
    by: agent-S-0043
stream: S-0043
tags: [scripts, docker]
touches: [scripts/test-server.sh, scripts/test-server-mounts.sh]
usage:
  source: log
  seconds: 282
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 4340
      cache_read: 817634
      cache_write: 23628
      cost: 0.2119
---
# T-0162 Keep the server test's build output out of the checkout, with a fake-docker test of it

## Work

The only thing `scripts/test-server.sh` writes into the tree as root is `server/bin`, from its `make build` step. Nothing reads that output.

- Build into a folder of the container that goes with it, such as `make build BINARY_DIR=/tmp/bin`. The containers stay root, so the named cache volumes keep working.
- Write `scripts/test-server-mounts.sh` after the pattern of `scripts/test-client-rust-mounts.sh`: a copy of the script in a scratch tree, with a fake `docker` and stubs for what else it calls. Fail it when `make build` writes under the mounted folder, or when a volume is mounted inside it.

## Done when

- `scripts/test-server-mounts.sh` fails on the script as it was and passes on the changed one.
- `scripts/test-server.sh` passes with a real Docker, and afterwards `find server ! -user "$(id -u)"` prints nothing in a checkout that had no `server/bin` before.

## Notes
