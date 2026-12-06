---
id: T-0110
type: task
nature: remediation
title: Add scripts/check-release-head.sh with a test that reproduces I-0011
status: done
parent: S-0033
owner: alex
created: 2026-11-29T13:35:22Z
updated: 2026-12-06T08:46:47Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:10Z
    by: agent-S-0033
  - to: in-progress
    at: 2026-12-06T08:31:10Z
    by: agent-S-0033
  - to: done
    at: 2026-12-06T08:46:47Z
    by: agent-S-0033
stream: S-0033
tags: [release, scripts]
touches: [scripts/check-release-head.sh, scripts/test-check-release-head.sh, scripts/test.sh]
usage:
  source: log
  seconds: 937
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 12
      output: 1866
      cache_read: 679650
      cache_write: 12374
      cost: 0.1361
---
# T-0110 Add scripts/check-release-head.sh with a test that reproduces I-0011

## Work

Waits for nothing. It is the first layer.

I-0011's tag `server/v0.11.1` points at `130a92b`, the head of a line of five commits that left main at `9b60c6c`. Its tree has no `release-server.yml`, so the tag started no workflow.

- Write `scripts/check-release-head.sh`, POSIX `sh` under `set -eu`, run from the root of the checkout that holds it. It fetches nothing and writes nothing.
- It exits non-zero, naming every reason, when any of these holds:
  - `HEAD` is detached or is a branch other than `main`;
  - `origin/main` does not resolve, or `HEAD` does not contain it;
  - a component under `projects:` in `system-flow.yaml` has no `.github/workflows/release-<name>.yml` in the tree of `HEAD`.
- Write `scripts/test-check-release-head.sh` against throwaway git repositories with a bare `origin`, in the style of `scripts/test-ensure-client-elixir-image.sh`. It needs no Docker and no network.
- Reproduce I-0011: a `chore: commit wip` commit on a line that left before the release workflows were added, checked out as `main` and containing `origin/main`. Only the workflow check refuses this shape.
- Cover also: a good `main`, a detached `HEAD`, another branch, and a `main` that lacks commits of `origin/main`.
- Run the test from `scripts/test.sh` beside the other script tests.

## Done when

- [ ] `scripts/test-check-release-head.sh` passes, and its I-0011 case fails when the workflow check is removed
- [ ] The check passes in this repository on a checkout of `main` that contains `origin/main`
- [ ] `scripts/test.sh` runs the test and names it among the failures when it fails

## Notes
