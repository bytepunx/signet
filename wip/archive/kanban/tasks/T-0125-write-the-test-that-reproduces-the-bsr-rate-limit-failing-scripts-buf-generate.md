---
id: T-0125
type: task
nature: remediation
title: Write the test that reproduces the BSR rate limit failing scripts/buf-generate.sh
status: done
parent: S-0023
owner: alex
created: 2026-12-06T08:31:08Z
updated: 2026-12-06T22:17:22Z
transitions:
  - to: ready
    at: 2026-12-06T22:15:55Z
    by: agent-S-0023
  - to: in-progress
    at: 2026-12-06T22:15:55Z
    by: agent-S-0023
  - to: done
    at: 2026-12-06T22:17:22Z
    by: agent-S-0023
stream: S-0023
tags: [ci]
touches: [scripts/test-buf-generate.sh]
usage:
  source: log
  seconds: 87
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 12
      output: 4739
      cache_read: 903258
      cache_write: 19623
      cost: 0.2109
---
# T-0125 Write the test that reproduces the BSR rate limit failing scripts/buf-generate.sh

## Work

This is the test that reproduces I-0007 and I-0005. It waits for no other task, and the task after it waits for it: it must fail against the committed `scripts/buf-generate.sh` before that script is changed.

- Write `scripts/test-buf-generate.sh`, POSIX `sh` under `set -eu`, quoted for zsh and bash, in the style of `scripts/test-ensure-client-elixir-image.sh`: a fake `docker` first on `PATH`, no network, no real Docker, no BSR.
- Build a fixture repository in a temporary directory: `git init`, a copy of `scripts/buf-generate.sh` at `scripts/buf-generate.sh`, a `proto/proto/` with one `.proto` file, and a component folder with a `buf.gen.yaml`. The fake `docker` records each call and writes one generated file into the component's `out` folder, so a run that reaches it is a run that asked the BSR.
- Cases, each named in the output:
  - A first run calls `docker` once and generates the file.
  - A second run with nothing changed calls `docker` no more, and the generated file is in place: the cache served it.
  - Changing a `.proto` file, the component's `buf.gen.yaml`, or the arguments after the component calls `docker` again.
  - A `docker` that fails with `Failure: resource_exhausted: too many requests` on its first two calls and succeeds on its third makes the script succeed, when `BUF_GENERATE_RETRY_WAIT=0` is set.
  - A `docker` that always fails that way makes the script exit non-zero after `BUF_GENERATE_ATTEMPTS` calls, and its output names `BUF_TOKEN`.
  - A `docker` that fails with any other error is not retried: one call, and the script exits with its error.
  - `BUF_GENERATE_NO_CACHE=1` calls `docker` on every run.
- Do not wire it into `scripts/test.sh` here: the next task does, once the cases pass.

## Done when

- `scripts/test-buf-generate.sh` runs offline and covers every case above.
- Run against the committed `scripts/buf-generate.sh`, the cache, retry, and hint cases fail and the other-error case passes. Record that run in the task's Notes.

## Notes

Run on 2026-12-06 against the committed `scripts/buf-generate.sh`: 14 cases fail and 7 pass, exit 1.

- Failing: every cache case, the three retry and hint cases, and `BUF_GENERATE_NO_CACHE=1` stores nothing.
- Passing: first run generates, other arguments and other inputs never cached, a failed generate stores nothing, another error is not retried, `BUF_GENERATE_NO_CACHE=1` always generates, and `BUF_TOKEN` is passed by name only.

The test has cases beyond the list above, for the narrower cache rule in the narrative's Decisions.
