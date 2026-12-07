---
id: T-0161
type: task
nature: remediation
title: Run the Elixir client's containers as the caller, with a fake-docker test of it
status: done
parent: S-0043
owner: alex
created: 2026-12-07T02:11:31Z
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
touches: [scripts/test-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/publish-client-elixir.sh, scripts/elixir-container.sh, scripts/test-client-elixir-mounts.sh]
usage:
  source: log
  seconds: 282
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 15
      output: 5338
      cache_read: 1005690
      cache_write: 29063
      cost: 0.2606
---
# T-0161 Run the Elixir client's containers as the caller, with a fake-docker test of it

## Work

`deps/`, `_build/`, and `lib/gen/` must persist on the host, so the three Elixir scripts run their containers as the caller rather than moving the output out of the tree.

- Put what the three scripts share in `scripts/elixir-container.sh`, sourced after `elixir-lock.sh`.
- Pass `--user "$(id -u):$(id -g)"` on every `docker run`, with `HOME` and `HEX_HOME` set to writable paths in the container. The image installs Hex under `/opt/hex` as root. `MIX_HOME` stays, because the container only reads it.
- Take back what earlier runs left: when a file under `client-elixir/deps`, `_build`, or `lib/gen` is not the caller's, give those three folders to the caller through a container of the toolchain image before the first run. The main checkout holds such folders today, and a run as the caller cannot write them.
- Extend `scripts/test-client-elixir-mounts.sh` to cover `test-client-elixir.sh` too and to fail a `docker run` without the caller's `--user`. Its fake `docker` stops parsing at an option it does not know, so teach it `--user`.

## Done when

- `scripts/test-client-elixir-mounts.sh` fails on the scripts as they were and passes on the changed ones, for all three scripts.
- `scripts/test-client-elixir.sh`, `scripts/integration-client-elixir.sh`, and `scripts/publish-client-elixir.sh --dry-run client-elixir/v0.0.0` pass with a real Docker.
- After those three runs, `find client-elixir ! -user "$(id -u)"` prints nothing.

## Notes
