---
id: T-0194
type: task
nature: improvement
title: Document when the Elixir toolchain image is built and what to do when that build hangs unattended
status: done
parent: S-0050
owner: alex
created: 2026-12-07T23:54:53Z
updated: 2026-12-08T01:21:19Z
transitions:
  - to: ready
    at: 2026-12-08T01:19:42Z
    by: agent-S-0050
  - to: in-progress
    at: 2026-12-08T01:19:42Z
    by: agent-S-0050
  - to: done
    at: 2026-12-08T01:21:19Z
    by: agent-S-0050
stream: S-0050
tags: [docs]
touches: [design/tech/elixir.md]
usage:
  source: log
  seconds: 97
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 18
      output: 4155
      cache_read: 905248
      cache_write: 37856
      cost: 0.2792
---
# T-0194 Document when the Elixir toolchain image is built and what to do when that build hangs unattended

## Work

In `design/tech/elixir.md`, under `## Building and testing`, add a short paragraph and bump `updated`:

- The image is built only when it is missing, `client-elixir/Dockerfile` changed, or `SIGNET_REBUILD=1` (`scripts/ensure-client-elixir-image.sh`). A current image needs no registry.
- A build or pull that is needed can still hang in an unattended session, in Docker Desktop's credential helper (I-0003). The recorded workaround is to point `DOCKER_CONFIG` at a folder whose `config.json` is `{}`, for that command only.
- Changing `~/.docker/config.json` is the operator's choice. No script changes it.

Waits for no task.

## Done when

- `## Building and testing` says both, and links I-0003.
- `scripts/lint-md.sh` passes.

## Notes
