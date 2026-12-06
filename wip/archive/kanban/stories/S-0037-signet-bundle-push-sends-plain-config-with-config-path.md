---
id: S-0037
type: story
nature: feature
title: signet bundle push sends plain config with --config-path
status: done
owner: alex
created: 2026-12-06T08:21:17Z
updated: 2026-12-06T22:14:53Z
transitions:
  - to: ready
    at: 2026-12-06T08:29:41Z
    by: alex
  - to: in-progress
    at: 2026-12-06T08:29:46Z
    by: agent-S-0037
  - to: review
    at: 2026-12-06T08:54:39Z
    by: agent-S-0037
  - to: in-progress
    at: 2026-12-06T08:58:01Z
    by: flai
  - to: review
    at: 2026-12-06T22:14:31Z
    by: agent-S-0037
  - to: done
    at: 2026-12-06T22:14:53Z
    by: alex
blocked:
  - from: 2026-12-06T09:00:48Z
    until: 2026-12-06T21:18:07Z
    reason: awaiting the operator on TH-0041
tags: [server]
topics: [bundle, gitops, cli]
touches: [server/cmd/signet/bundle_cmd.go, server/cmd/signet/bundle_cmd_test.go, server/internal/gitops/sync.go, server/internal/gitops/sync_test.go, server/internal/api/gitops.go, server/internal/api/gitops_test.go, server/docs/cli.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/summary.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/I-0021-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 3165
  priced_by: harness
  turns:
    - day: 2026-12-06
      ceremony: 4
      test_runs: 1
      work: 189
  models:
    - model: claude-sonnet-5-5
      input: 408
      output: 41306
      cache_read: 39233692
      cache_write: 433063
      cost: 6.0695
  strategic:
    - kind: planner
      seconds: 104
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 42
          output: 14591
          cache_read: 1249677
          cache_write: 86880
          cost: 0.6185
    - kind: orchestrator
      seconds: 28
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 32
          output: 205
          cache_read: 723077
          cache_write: 184083
          cost: 0.609
cost_of_delay:
  value: 150
  by: planner-S-0037
  at: 2026-12-06T08:24:59Z
forecast:
  duration: 45m
  delivery: 2026-12-06T09:15:00Z
  basis: "flai forecast gave 4m from size 7; raised to 45m because the story is four tasks that add a server fix and four tests, not a CLI flag alone"
  by: planner-S-0037
  at: 2026-12-06T08:24:59Z
finalized:
  by: alex
  at: 2026-12-06T08:29:36Z
---
# S-0037 signet bundle push sends plain config with --config-path

## Goal

`signet bundle push` can carry plain config as well as secrets, so a project with no registered git repository can put `config/<namespace>/<service>.yaml` into a local signet. broadkeep's S-0002 needs this to push its api config and to add its two applications to portcullis's config (`authstar/portcullis`) in a local kluster cluster.

## Acceptance criteria

- [x] `signet bundle push` takes `--config-path` (default empty, meaning no config). When it is set, the tarball includes the `.yaml` files under that path in the HEAD commit, and `SyncBundleHeader.config_path` is set to it.
- [x] The server's existing SyncBundle handling (`server/internal/api/gitops.go`, `GetConfigPath`) stores that config, and a second push of the same commit stores nothing new.
- [x] A push with `--config-path` and no secrets under `--secrets-path` succeeds, rather than failing with "no .yaml files found".
- [x] A test covers a bundle holding both config and secrets, and one holding config alone.
- [x] The CLI docs and `bundle push --help` describe the flag.

## Tasks

- T-0120 SyncFromDir treats an absent secrets directory as no secrets
- T-0121 validateBundleScope accepts a bundle with no secrets directory
- T-0122 bundle push takes --config-path and bundles plain config
- T-0123 Document bundle push --config-path in the CLI reference

## Notes

Requested by broadkeep's S-0002 (thread TH-0002, Q3). The operator asked for this story and will tell broadkeep when the release is out.

What the code does now:

- `server/cmd/signet/bundle_cmd.go` sets only `SecretsPath` in the `SyncBundleHeader` (line 143) and adds to the tarball only the files under `--secrets-path`.
- signetd already reads `GetConfigPath()` from the header (`server/internal/api/gitops.go:499`).
- kluster already pushes config through its own Go client (`kluster-lib/addon/signet_admin.go`, `pushSignetBundle`).

So this is a CLI-only change.

### Planning

The note above is not the whole of it. A config-only bundle fails on the server too: `Syncer.SyncFromDir` (`server/internal/gitops/sync.go`) returns the walk error when the bundle has no `secrets/` directory, and for a workload caller `validateBundleScope` (`server/internal/api/gitops.go`) does the same. Criterion 3 needs both fixed, so the plan has two server tasks as well as the CLI one.

Layers:

1. T-0120, T-0121, T-0122, which touch no common file and wait for none.
2. T-0123, the docs, after T-0122 for the flag's name, help, and output.

Touches:

- Declared: `server/cmd/signet/bundle_cmd.go`, kept. The declared folder `docs` is narrowed to `server/docs/cli.md`, the only file that documents `bundle push`; the root `docs/` tree does not mention it. No folder touch is kept.
- Layout: `server/cmd/signet/bundle_cmd_test.go` is new, next to the other `*_test.go` files in that package.
- Design and code reading: the four files under `server/internal/gitops/` and `server/internal/api/` are where the two failures are. `flai touches suggest` listed only repository-wide co-changes (`design/draft.md`, `server/docs/cli.md` is not among them), so they are not used.
- Tag `server`; topics `bundle`, `gitops`, `cli`.

Figures:

- Forecast 45m, delivery 2026-12-06T09:15:00Z. `flai forecast` gave 4m, from 29 s per unit of size on a size of 7; this story is four tasks with a server fix and new tests, so I raised it.
- Cost of delay 150 USD a week. The operator gave no inputs; I set the value from `planning.hour_rate` 150 for the hour of broadkeep work this story holds up. The operator may change it.
- No `after` on another story: this story reads nothing another story writes.
- 2026-12-06T08:58:01Z: moved to in-progress: flai serve's kluster deploy of S-0037 failed at the deploy step, at commit 89f887e7d4b5
