---
id: T-0182
type: task
nature: improvement
title: The manifest declares a test tier per script, selected by the paths that script reads
status: done
parent: S-0048
owner: alex
created: 2026-12-07T21:31:13Z
updated: 2026-12-07T21:49:20Z
transitions:
  - to: ready
    at: 2026-12-07T21:39:26Z
    by: agent-S-0048
  - to: in-progress
    at: 2026-12-07T21:39:26Z
    by: agent-S-0048
  - to: done
    at: 2026-12-07T21:49:20Z
    by: agent-S-0048
stream: S-0048
tags: [ci, scripts]
touches: [system-flow.yaml, scripts/test-tiers.sh]
usage:
  source: log
  seconds: 594
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 46
      output: 16428
      cache_read: 3002808
      cache_write: 96959
      cost: 0.7873
---
# T-0182 The manifest declares a test tier per script, selected by the paths that script reads

## Work

First layer: the other tasks name these tiers and this test.

Write `scripts/test-tiers.sh` first, so that it fails on today's manifest. It builds a scratch git repository holding a copy of `system-flow.yaml` and a fake script at each tier's command, runs the real `flai test <path> --json` there, and asserts the tiers each sample path selects:

- `design/workflows/roles/orchestrator.md`: `markdown` alone (I-0025, S-0025).
- A script under `scripts/` and a file under `docs/`: that script's test and `markdown` (S-0040).
- A file under `client-typescript/src/`: `client-typescript` alone (S-0044).
- A file under `proto/proto/`: `proto`, `server`, every client, and `client-elixir-mounts`.
- `scripts/buf-generate.sh`: its test, `server`, and every client but `client-elixir`.

It also fails when a script that `scripts/test.sh` runs is no tier's command, when a tier's paths leave out its own command, or when a sub-project under `projects` has no tier.

Then declare `tests` with `flai manifest set tests=<JSON>`, never by hand. Run it yourself in the story's worktree and check with `git diff` that it wrote the worktree's `system-flow.yaml`; ask on a thread if it did not, or if it is refused. List the cheap tiers first, all `format: plain`:

- `markdown`: `scripts/lint-md.sh`, for `**/*.md` and its configuration.
- One tier per script test, and one for `scripts/test-tiers.sh`, which `system-flow.yaml` and `scripts/test.sh` select too.
- One tier per component, `scripts/test-<component>.sh`, for its folder, its script, and what that script reads outside the folder.

Take each tier's paths from what its script copies, mounts, or sources, not from the filters in `ci.yml`. `test-kluster-deploy.sh` renders `server/deploy/helm/signet`, `test-workflow-secrets.sh` reads every workflow, and `test-client-elixir-mounts.sh` reads `proto/proto`. Set no `parallel`, `all_only`, or `queue`, and add no integration or smoke tier.

## Done when

- `scripts/test-tiers.sh` fails on the manifest without `tests` and passes with it.
- `flai test` on one markdown file runs the `markdown` tier and no other.
- `flai test --all` passes, running every script that `scripts/test.sh` runs.
- `flai check --strict` reports no `manifest.tests` finding.

## Notes
