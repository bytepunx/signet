---
id: T-0105
type: task
nature: feature
title: Document the kluster scripts for operators and in scripts/README.md
status: done
parent: S-0035
owner: alex
created: 2026-11-08T00:08:29Z
updated: 2026-11-08T00:34:57Z
transitions:
  - to: ready
    at: 2026-11-08T00:34:07Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-08T00:34:07Z
    by: agent-S-0035
  - to: done
    at: 2026-11-08T00:34:57Z
    by: agent-S-0035
stream: S-0035
tags: [scripts, kluster, docs]
touches: [docs/operators/kluster.md, docs/operators/index.md, scripts/README.md]
after: [T-0101, T-0102, T-0103]
usage:
  source: log
  seconds: 50
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 6
      output: 1810
      cache_read: 389042
      cache_write: 7985
      cost: 0.0859
---
# T-0105 Document the kluster scripts for operators and in scripts/README.md

## Work

Wait for T-0101, T-0102, and T-0103: the document describes what they do, so write it from the scripts as they stand.

- Add a row for each of `kluster-env.sh`, `kluster-build.sh`, `kluster-deploy.sh`, `kluster-teardown.sh`, and their four `test-kluster-*.sh` scripts to the table in `scripts/README.md`.
- Write `docs/operators/kluster.md`, front matter with `title`, `updated`, and `status`, saying: what a story's namespace holds (a `signetd` built from the story's worktree, the chart from the same tree, its own CockroachDB, master key, and audit chain key), the namespace and release names (`s-nnnn` and `signet-s-nnnn`; the default namespace `signet` and release `signet`), why the release name differs (cluster-scoped ClusterRole and ClusterRoleBinding), the host's prerequisites (`kluster`, `docker`, `helm`, and `kubectl` on `PATH`), the profile assumption (kluster's `spire` profile, so nothing else installs signet in `signet`), how to run the scripts by hand against an existing cluster, the `SIGNET_KLUSTER_TRUST_DOMAIN` setting with its default, and that `flai guard` refuses agents `flai kluster up`, `deploy`, `teardown`, and `promote`, so the operator runs them or turns on the `kluster` host action. Link system-flow's `design/system/kluster.md` by its repository name, not by a relative path.
- Add a row for the document to the table in `docs/operators/index.md`, beside `release.md` and `smoke-tests.md`.
- Do not duplicate the E-0003 stories' content: the make target for a local build and the released-chart mode belong to the other stories of that epic.

## Done when

- `scripts/README.md` lists the eight scripts.
- `docs/operators/kluster.md` covers each item above, `docs/operators/index.md` lists it, and the markdown lint passes.
- `flai check --strict` is clean.

## Notes
