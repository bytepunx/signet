---
id: T-0300
type: task
nature: remediation
title: "Add scripts/kluster-ready.sh and its test: say whether the Docker daemon and the cluster answer before a story goes to review"
status: done
parent: S-0081
owner: alex
created: 2026-12-09T18:25:53Z
updated: 2026-12-09T18:36:48Z
transitions:
  - to: ready
    at: 2026-12-09T18:36:08Z
    by: agent-S-0081
  - to: in-progress
    at: 2026-12-09T18:36:08Z
    by: agent-S-0081
  - to: done
    at: 2026-12-09T18:36:48Z
    by: agent-S-0081
stream: S-0081
tags: [scripts, kluster]
touches: [scripts/kluster-ready.sh, scripts/test-kluster-ready.sh, scripts/test.sh, system-flow.yaml, scripts/README.md]
usage:
  source: log
  seconds: 40
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 2591
      cache_read: 584985
      cache_write: 23264
      cost: 0.1775
---
# T-0300 Add scripts/kluster-ready.sh and its test: say whether the Docker daemon and the cluster answer before a story goes to review

## Work

Write `scripts/kluster-ready.sh`, a sibling of `scripts/kluster-needed.sh` in style (POSIX `sh` under `set -eu`, a `die` helper, an `answer` trap so that any unplanned exit reads as 2, a header saying what it does and its exits). It says whether the deploy `flai serve` makes when a story moves to review can reach what it needs, so a story's agent learns of a stopped Docker daemon before the move rather than from a send-back (I-0059).

- Exit 0: `docker info` answers, and `flai kluster status` says the cluster runs.
- Exit 1: one of those fails. Print which one, the first lines of the tool's error, and the remedy for the operator: start the Docker daemon, then `flai kluster up` if the cluster is stopped. The script starts and restarts nothing: `flai guard` refuses an agent `up`, and the daemon is the operator's.
- Exit 2: it could not tell, as with `docker` or `flai` missing from `PATH`. Name the tool.
- It writes nothing and takes no argument.
- Say in the header that it cannot stop the deploy of a story that needs none, which `flai serve` makes whatever this answers: it spares only the story's agent a send-back it could have seen coming, and the daemon may still stop between the check and the deploy.

Write `scripts/test-kluster-ready.sh` as the other `scripts/test-kluster-*.sh` do: fake `docker` and `flai` executables first on `PATH` in a `mktemp -d`, no Docker, no cluster, no network. Cases: both answer (0); `docker info` fails with the I-0059 text `Cannot connect to the Docker daemon at unix:///var/run/docker.sock` (1, the text and the remedy named); the daemon answers but `flai kluster status` fails or says the cluster is stopped (1); `docker` missing (2); `flai` missing (2).

Register it: add `ready` to the list in `scripts/test.sh` that runs the `kluster-*` tests, add a `kluster-ready` tier to the `tests` list of `system-flow.yaml` with the paths of the two scripts (`scripts/test-tiers.sh` fails on a script `test.sh` runs that has no tier, as D-0064 records), and add a row to the table in `scripts/README.md`, next to `kluster-needed.sh`.

This task waits for none: it is the first layer.

## Done when

- `scripts/kluster-ready.sh` exits 0, 1, and 2 as above, with each case of `scripts/test-kluster-ready.sh` passing offline.
- `scripts/test.sh` runs the new test, and `flai test scripts/kluster-ready.sh` selects and passes the `kluster-ready` tier.
- `scripts/test-tiers.sh` passes.
- `scripts/README.md` lists both scripts.
- `flai check --strict` is clean.

## Notes
