---
id: E-0003
type: epic
nature: feature
title: Local test path for signet through kluster
status: done
owner: alex
created: 2026-11-06T17:38:11Z
updated: 2026-11-09T05:49:46Z
transitions:
  - to: ready
    at: 2026-11-08T00:09:25Z
    by: alex
  - to: in-progress
    at: 2026-11-08T00:09:49Z
    by: agent-S-0035
  - to: review
    at: 2026-11-08T01:10:21Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-09T04:32:04Z
    by: alex
  - to: review
    at: 2026-11-09T04:49:46Z
    by: alex
  - to: done
    at: 2026-11-09T05:49:46Z
    by: alex
tags: [server]
topics: [release, ci, github, testing]
touches: [server/deploy/helm/signet, scripts, Makefile, docs/operators]
usage:
  source: sum
  seconds: 2776
  priced_by: harness
  turns:
    - day: 2026-11-08
      ceremony: 2
      test_runs: 2
      hand_edits: 2
      work: 58
  models:
    - model: claude-sonnet-5-5
      input: 172
      output: 52994
      cache_read: 11391854
      cache_write: 233823
      cost: 2.5161
  strategic:
    - kind: planner
      seconds: 371
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 60
          output: 26784
          cache_read: 2702003
          cache_write: 130673
          cost: 1.0609
    - kind: orchestrator
      seconds: 113
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 54
          output: 392
          cache_read: 1255256
          cache_write: 250235
          cost: 1.3222
cost_of_delay:
  inputs:
    time_lost_per_cycle: 2h
    by: alex
    at: 2026-11-06T17:38:11Z
---
# E-0003 Local test path for signet through kluster

## Outcome

A developer or an agent brings up signet on a local k3d cluster through `bytepunx/kluster` in one command, in either of two modes, and the smoke-test harness runs against it:

- **Released:** kluster installs a chosen signet release from `oci://ghcr.io/bytepunx/charts/signet`, or the latest when none is chosen, and records the version it pinned. Today kluster's signet addon installs with the constraint `> 0.0.0` and has no flag, config, or pin for a version, so a fresh cluster gets whatever chart is newest, and nothing in kluster or signet checks what it got.
- **Local build:** a Make target behind a script under `scripts/` builds the `signetd` image from the working tree, imports it into the k3d cluster, and installs `server/deploy/helm/signet` with kluster's dev values, so a change is exercised in a real cluster before it is released.

Why: the mono-repo release flow (E-0002) publishes the chart and image on every `server/v*` tag, but nothing proves a release, or a working tree, comes up on a cluster. `design/conventions/tooling.md` names kluster as the cluster for local testing, and `scripts/smoke.sh` builds the echo images but cannot run the harness. kluster is a separate repository outside flai: the stories here deliver signet's side and name what kluster must gain, which is done in kluster.

Done when:

- `kluster up --profile signet` installs the signet release the operator names, or the latest, and prints the chart version and image tag it installed.
- A `make` target in this repository builds, imports, and installs the working tree's signet on a kluster cluster, and `docs/operators/` says how.
- `scripts/smoke.sh` runs the harness against whichever signet the cluster has, with the echo images built locally, and `smoke-images.yml` pushes all five echo images from this repository.
- kluster depends on the admin stubs at their mono-repo module path (`github.com/bytepunx/signet/server`), not the retired `github.com/bytepunx/signet` v0.10.4 path, which can no longer be bumped.

## Stories
- S-0035 Write the project's kluster build, deploy, and teardown scripts and name them in the kluster: block

## Notes

Found 2026-11-06 while reviewing the state of the mono-repo move: `server/v0.11.3` and chart 0.11.3 published green, kluster picks them up only through the unpinned `> 0.0.0` constraint, and `smoke-images.yml` failed on `main` for all five images with `denied: permission_denied: write_package`, because the `signet-echo-*` packages on ghcr.io were created by the retired `signet-clients` repository and this repository's Actions have no write access to them (an operator fix in each package's settings, see the issue recorded alongside this epic).
- 2026-11-08T00:09:25Z: moved to ready: follows S-0035, which moved to ready
- 2026-11-08T00:09:49Z: moved to in-progress: follows S-0035, which moved to in-progress
- 2026-11-08T01:10:21Z: moved to review: follows S-0035, which moved to review
- 2026-11-09T04:32:04Z: moved to in-progress: follows S-0035, which moved to in-progress
- 2026-11-09T04:49:46Z: moved to review: follows S-0035, which moved to review
- 2026-11-09T05:49:46Z: moved to done: follows S-0035, which moved to done
