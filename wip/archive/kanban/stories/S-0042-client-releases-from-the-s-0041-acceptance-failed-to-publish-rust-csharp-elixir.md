---
id: S-0042
type: story
nature: remediation
title: "Client releases from the S-0041 acceptance failed to publish: rust, csharp, elixir, python, and typescript reached no registry, so signet-client 0.7.1's acquire_lock fix is not on crates.io"
status: done
owner: alex
created: 2026-12-07T01:35:33Z
updated: 2026-12-07T19:12:21Z
transitions:
  - to: ready
    at: 2026-12-07T01:35:36Z
    by: alex
  - to: in-progress
    at: 2026-12-07T01:35:41Z
    by: agent-S-0042
  - to: review
    at: 2026-12-07T02:01:40Z
    by: agent-S-0042
  - to: in-progress
    at: 2026-12-07T04:41:10Z
    by: alex
  - to: review
    at: 2026-12-07T04:47:09Z
    by: agent-S-0042
  - to: done
    at: 2026-12-07T19:12:21Z
    by: alex
blocked:
  - from: 2026-12-07T04:47:11Z
    until: 2026-12-07T04:47:15Z
    reason: awaiting the operator on TH-0054
tags: [client-rust]
topics: [release, ci]
touches: [scripts/test-client-rust.sh, scripts/test-client-rust-mounts.sh, client-rust/README.md, scripts/publish-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/test-client-elixir-mounts.sh, client-elixir/README.md, client-elixir/mix.exs, client-python/pyproject.toml, scripts/test-client-python.sh, scripts/check-client-python-dist.sh, ".github/workflows/release-client-python.yml", ".github/workflows/release-client-typescript.yml", ".github/workflows/release-client-csharp.yml", scripts/test-release-workflows.sh, client-typescript/package.json, client-typescript/README.md, client-csharp/README.md, scripts/test.sh, scripts/README.md, docs/operators/release.md, design/system/release.md, design/issues/summary.md, design/issues/I-0028-integration-client-elixir-sh-and-publish-client-elixir-sh-fail-at-stub.md, client-elixir/test/package_version_test.exs, design/issues/I-0032-every-client-release-but-go-failed-to-publish-because-no-check-ran-a-client-s.md, design/issues/I-0033-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md, ".github/workflows/ci.yml", ".github/workflows/system-flow-check.yml", design/tech/README.md, design/tech/npm.md, design/issues/I-0017-test-scripts-that-run-docker-leave-root-owned-files-in-the-story-worktree-so.md, design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1957
  priced_by: harness
  turns:
    - day: 2026-12-07
      ceremony: 1
      test_runs: 3
      hand_edits: 3
      work: 78
  models:
    - model: claude-sonnet-5-5
      input: 254
      output: 108945
      cache_read: 27190121
      cache_write: 688749
      cost: 6.4459
  strategic:
    - kind: planner
      seconds: 51738
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 142
          output: 18424
          cache_read: 13426404
          cache_write: 83383
          cost: 1.8607
    - kind: orchestrator
      seconds: 193
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 91
          output: 702
          cache_read: 2042079
          cache_write: 539117
          cost: 1.6946
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1h
    by: alex
    at: 2026-12-07T19:08:08Z
  value: 150
  by: planner-S-0042
  at: 2026-12-07T19:08:28Z
forecast:
  duration: 48m
  delivery: 2026-12-07T02:40:00Z
  basis: "flai forecast: 102 s per unit of size over 7 done remediation stories, size 28 (3 criteria, 25 touches). Waits on the operator for registry settings are not counted."
  by: planner-S-0042
  at: 2026-12-07T01:39:13Z
---
# S-0042 Client releases from the S-0041 acceptance failed to publish: rust, csharp, elixir, python, and typescript reached no registry, so signet-client 0.7.1's acquire_lock fix is not on crates.io

## Goal

The release push from S-0041's acceptance (2026-12-07T00:05Z) tagged client-rust/v0.7.1, client-csharp/v0.7.1, client-elixir/v0.2.1, client-python/v0.6.1, and client-typescript/v0.10.1, and every one of those release workflows failed. Only client-go, proto, and server published. crates.io still tops out at signet-client 0.6.0, so S-0038's fix (69d384f, queue the first restart-lock request before awaiting the call) is unpublished, and authstar's S-0083 is blocked on it (authstar TH-0167). client-rust/v0.7.0 failed the same way on 2026-11-06.

Make each failing client release workflow publish, then publish the five versions above.

Known causes:

- Rust (run 47720037877): the Test step runs `scripts/test-client-rust.sh`, which mounts the Docker named volume `signet-client-rust-target` at `client-rust/target`. That leaves `client-rust/target` root-owned on the runner. The host-side `cargo publish` then fails with: `failed to create directory .../client-rust/target/package/tmp-crate: Permission denied (os error 13)`.
- C# (run 47720030605): `Input required and not supplied: user` in the NuGet publish step.
- Python (run 47720034733): the "Build sdist and wheel" step exits 1. Cause not yet read.
- Elixir (run 47720034464): "Publish to hex.pm" exits 1. Cause not yet read.
- TypeScript (run 47720038296): the "Build, test, publish to npm, and release" job fails. Cause not yet read.

## Acceptance criteria
~- [ ] Each of the five client release workflows publishes on a release tag, with the cause of each failure recorded and fixed~
~- [ ] signet-client 0.7.1 (or later, with S-0038's fix) is on crates.io, and the other four clients' tagged versions are on their registries~
- [x] An issue records the failures and is closed, naming the fixes

## Tasks
- T-0149 Let the Rust release's cargo publish write to its target directory
- T-0150 Have the C# release find NUGET_USER, and say so plainly when it is missing
- T-0151 Fix the Python release's check that the wheel holds the stubs
- T-0152 Mount the repository in the Elixir publish and integration scripts, and close I-0028
- T-0153 Publish the TypeScript client with an npm that supports trusted publishing
- T-0154 Note the unpublished versions in four client READMEs, so the next release cuts new ones
- T-0155 Record the five publish failures in an issue, close it, and update the release docs
- T-0156 Keep client-rust/target off the host in the Rust test script
- T-0157 Mount proto/ where the Elixir publish and integration scripts generate stubs
- T-0158 Put the generated stubs into the Python wheel and sdist
- T-0159 Publish TypeScript with an npm that does trusted publishing, and fail C# early without NUGET_USER
- T-0160 Wire the tests, correct the release docs, and record the failures in a closed issue

## Notes

Raised by the operator from authstar, where S-0083 waits on the crates.io release.

### Planning

Touches, none declared before. `flai touches suggest`, seeded with the five release workflows, `scripts/test-client-rust.sh`, and `design/system/release.md`, listed `docs/operators/release.md`, `scripts/README.md`, and `scripts/set-release-secrets.sh`.

| Touch | From |
|-------|------|
| `scripts/test-client-rust.sh` | declared in the goal |
| `docs/operators/release.md`, `scripts/README.md` | co-change |
| `design/system/release.md` | design |
| The other scripts, workflows, and client files | layout, as the story agent's tasks T-0156 to T-0159 name them |
| `design/issues/summary.md`, I-0028 | layout and I-0028 |

Left out: `scripts/set-release-secrets.sh`, which no task changes, and the Rust and Elixir release workflows, whose fixes are in the scripts they call. The new issue file has no name yet, and closing its task adds it.

Forecast: 48m and 02:40Z stand as `flai forecast` gave them with these touches. The 6m it gave with no touches was too low for five separate failures.

Cost of delay: 150 USD a week stands as `flai cod` gave it, from the operator's input of 1h of time lost per cycle at 150 USD an hour.

Tasks: T-0149 to T-0155 were the planner's, written while the story agent wrote T-0156 to T-0160. They duplicated those, and the story agent cancelled them (TH-0055).

### For the reviewer

alex struck the two criteria that needed a publish (2026-12-07, I-0034). The causes are recorded in I-0032 and the repository's fixes are in, but no workflow has published yet. No story tracks the publish now.

Registry settings (TH-0054):

- `NUGET_USER` is set, as a repository secret of `bytepunx/signet` (2026-12-07T04:46:49Z). `scripts/set-release-secrets.sh check` reports every secret present. Its value cannot be read, so only a publish shows that it names the policy's account.
- The trusted publishers on PyPI, npm, and nuget.org are not confirmed. They cannot be seen from here.

Then accept and publish. `flai release S-0042 --dry-run` on the branch plans rust 0.7.2, csharp 0.7.2, elixir 0.2.2, python 0.6.2, and typescript 0.10.2. The tagged 0.7.1, 0.7.1, 0.2.1, 0.6.1, and 0.10.1 stay unpublished, because a re-run uses the tagged commit's files. C# 0.7.1 is the exception: it failed only on the secret, so re-running run 47720030605, now that it is set, would publish it.

Checked here without publishing:

| Client | Check |
|--------|-------|
| rust | Tests in Docker, then `cargo publish --dry-run` as the host user |
| python | sdist and wheel built, checked for the stubs, and the wheel imported |
| elixir | Publish dry run, docs build, and integration tests |
| typescript | Build, test, and `npm publish --dry-run` on Node 22 with npm 11.21.3 |
| csharp | `dotnet pack` holds the generated types; the missing-secret step run both ways |

The agent asked for no kluster deploy: the branch changes no server code. flai serve deployed `6aabfdb` at the first review, and it passed.
- 2026-12-07T04:41:10Z: moved to in-progress: criteria
