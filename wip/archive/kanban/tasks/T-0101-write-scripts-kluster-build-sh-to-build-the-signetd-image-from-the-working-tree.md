---
id: T-0101
type: task
nature: feature
title: Write scripts/kluster-build.sh to build the signetd image from the working tree
status: done
parent: S-0035
owner: alex
created: 2026-11-08T00:08:00Z
updated: 2026-11-08T00:33:59Z
transitions:
  - to: ready
    at: 2026-11-08T00:14:15Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-08T00:14:16Z
    by: agent-S-0035
  - to: done
    at: 2026-11-08T00:33:59Z
    by: agent-S-0035
stream: S-0035
tags: [scripts, kluster]
touches: [scripts/kluster-build.sh, scripts/test-kluster-build.sh]
after: [T-0100]
usage:
  source: log
  seconds: 1183
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 10
      output: 3170
      cache_read: 681546
      cache_write: 13989
      cost: 0.1505
---
# T-0101 Write scripts/kluster-build.sh to build the signetd image from the working tree

## Work

Write `scripts/kluster-build.sh`, the `build` command of the manifest's `kluster:` block. It waits for T-0100 because it sources `scripts/kluster-env.sh` for the image name.

- Run from the repository root of the checkout flai builds (the story's worktree or `.flai-cache/kluster/main`): `cd "$(dirname "$0")/.."`.
- Require `FLAI_KLUSTER_IMAGES` and `FLAI_KLUSTER_TAG`; exit 2 with a message when either is empty.
- Run `docker build --target signetd -t "$signet_image" server` (the Dockerfile's `signetd` target, context `server/`, which holds the `Dockerfile` and the `go.mod`), echoing the command first as `scripts/build-echo-images.sh` does.
- Append `$signet_image` to the file `FLAI_KLUSTER_IMAGES` names, one reference a line, replacing the file's content.
- Build only `signetd`. The `signet` CLI image and the echo images are not loaded into the cluster here: the chart runs only `signetd`, and the echo images belong to the smoke-test story of E-0003. Say so in a header comment.

Write `scripts/test-kluster-build.sh` with a fake `docker` first on `PATH`, as `scripts/test-ensure-client-elixir-image.sh` does: assert the build arguments, the images file, and the refusals.

## Done when

- `scripts/kluster-build.sh` builds `ghcr.io/bytepunx/signetd:$FLAI_KLUSTER_TAG` and lists it in `FLAI_KLUSTER_IMAGES`, and `scripts/test-kluster-build.sh` passes against a fake `docker`.
- It exits 2 naming the variable when `FLAI_KLUSTER_IMAGES` or `FLAI_KLUSTER_TAG` is unset.
- `flai check --strict` and the markdown lint pass for the task's files.

## Notes
