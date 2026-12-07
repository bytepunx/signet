---
id: T-0163
type: task
nature: remediation
title: Wire the ownership tests into test.sh and CI, and correct the docs that say the containers write as root
status: done
parent: S-0043
owner: alex
created: 2026-12-07T02:11:38Z
updated: 2026-12-07T19:18:23Z
transitions:
  - to: ready
    at: 2026-12-07T19:17:41Z
    by: agent-S-0043
  - to: in-progress
    at: 2026-12-07T19:17:41Z
    by: agent-S-0043
  - to: done
    at: 2026-12-07T19:18:23Z
    by: agent-S-0043
stream: S-0043
tags: [scripts, docker]
touches: [scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", ".github/workflows/ci.yml", design/tech/elixir.md]
after: [T-0161, T-0162]
usage:
  source: log
  seconds: 42
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 4549
      cache_read: 857119
      cache_write: 24769
      cost: 0.2221
---
# T-0163 Wire the ownership tests into test.sh and CI, and correct the docs that say the containers write as root

## Work

This waits for T-0161 and T-0162, which write the helper and the tests it wires in and the behaviour it describes.

- Run `scripts/test-server-mounts.sh` from `scripts/test.sh` and from the `check` job of `system-flow-check.yml`, beside the other mounts tests.
- Add `scripts/elixir-container.sh` to the `client-elixir` path filter of `ci.yml`.
- In `scripts/README.md`, describe the new scripts and what `test-client-elixir-mounts.sh` now checks.
- In `design/tech/elixir.md`, under "Building and testing", say that the containers run as the caller, and replace the container-based removal of `deps/` and `_build/` with a plain one.

## Done when

- `scripts/test.sh` runs both mounts tests and they pass.
- `design/tech/elixir.md` no longer says the container writes as root.
- `flai check --strict` and `scripts/lint-md.sh` pass.

## Notes
