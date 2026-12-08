---
title: Release and CI
updated: 2026-12-08
status: active
topics: [all, release, ci, github]
---

# Release and CI

How a change goes from an accepted story to a published artifact, per component. The
decision behind this flow is [ADR-0001](../adrs/0001-the-mono-repo-releases-from-flai-tags-per-component-with-github-actions.md);
the operator's steps are in [docs/operators/release.md](../../docs/operators/release.md).

## Flow

```mermaid
flowchart LR
    PR[Pull request] --> CI["ci.yml: job per component, path-filtered"]
    CI --> Merge[Merge to main]
    Merge --> Accept["Operator accepts stories (flai archive)"]
    Accept --> Publish["flai release --pending: one bump per component, tag, push"]
    Publish --> Tag["component/vX.Y.Z"]
    Tag --> Rel["release-component.yml: version from tag, build, test, publish"]
    Rel --> Art[Artifacts in registries]
    Rel --> GH[GitHub Release named by the tag]
    Merge --> Main["publish-*-main.yml: main image and BSR push, path-filtered"]
```

1. **Pull request.** `.github/workflows/ci.yml` runs one job per component, each
   path-filtered to the component's folder and calling `scripts/test-<component>.sh`, the
   same script `make test` runs, plus the system-flow check. These jobs are the required
   status checks on `main`.
2. **Acceptance.** The operator accepts a story; `flai archive` merges it and commits.
   Nothing is tagged or pushed at acceptance.
3. **Publish.** The operator runs `scripts/fetch.sh`, which fetches and then runs
   `scripts/check-release-head.sh`, and then `flai release --pending`. The check refuses
   unless the branch checked out is `main`, `HEAD` contains `origin/main`, and the tree of
   `HEAD` holds every component's `release-<name>.yml`: a tag on a commit without the
   workflow starts no release, as `server/v0.11.1` did (I-0011). A bare
   `flai release --pending` and the board's Publish action run no such check; only flai
   can enforce it for every way of publishing. For each
   component with accepted stories since its last tag, flai computes the bump from the
   natures of those stories (see `design/conventions/git.md`), writes an annotated tag
   `<component>/vX.Y.Z` whose annotation lists the items, and pushes the tags. A `research`
   story contributes nothing.
4. **Release.** `.github/workflows/release-<component>.yml` runs on `push` of
   `<component>/v*`. It strips the `<component>/v` prefix to get the version, writes that
   version into the package where the ecosystem needs one, builds and tests as CI does,
   publishes the artifacts in the table below, and creates a GitHub Release named by the
   tag with the tag annotation and the commits since the previous `<component>/v*` tag as
   its body. No workflow commits to `main`. A run and its re-runs use the workflow and the
   scripts of the tagged commit, so a fix in the repository needs a new version.
5. **Main-branch publishing.** Two workflows run on pushes to `main` filtered to their
   folder: the server's `main` image and the proto module's BSR push, which keeps external
   consumers current between releases.

### What only a publish can show

A story is accepted before it is published. `flai accept` refuses an unticked criterion, and
`flai release --pending` tags only accepted work. So a criterion that needs a release tag, an
artifact on a registry, or a workflow run that only a push of `main` starts can never be
ticked in time (I-0034). The rule that keeps such a criterion out of a story, and holds the
follow-up story that checks the published result, is in the project additions of
[work-management.md](../conventions/work-management.md#project-additions). It is a written
rule: flai neither warns of such a criterion nor holds `after` until a publish.

### Tests before review

`flai test` and a story's close-out run the tiers of `system-flow.yaml`'s `tests` that the
changed paths select: the markdown lint, one tier per test script, and one per component,
each selected by the paths its script reads. A change that no tier selects runs no test.
A failing tier's report holds only the tail of its output, so each script keeps its own
tier and no tier runs `scripts/test.sh`: one tier over the whole suite lost why a
component failed behind what the later ones printed (I-0022). `scripts/test-tiers.sh`
fails when a tier runs it, or a failing script's output does not reach the report.
`make test` runs the whole suite. `scripts/test-tiers.sh` holds the selection, and fails
when a script of `test.sh` or a component has no tier. It runs in `make test` and in the
system-flow check.

The Rust tier never reads another checkout's build: each checkout has its own directory in
the shared build volume. In one directory, cargo took another worktree's later build for
this one's and tested it (I-0023). `scripts/test-client-rust-mounts.sh` holds the rule.

## Components

Tags carry the component's `name` from `system-flow.yaml`. The version is the tag with
the `<component>/v` prefix removed. Credentials are GitHub Actions secrets, or OIDC
trusted publishing where the registry supports it, in which case the publisher is
registered against this repository and the workflow filename below. A secret is one of
`bytepunx/signet` or an organization secret shared with it, and
`scripts/set-release-secrets.sh check` counts both.

| Component | Workflow | Trigger | Artifacts | Registry | Credential |
|-----------|----------|---------|-----------|----------|------------|
| server | `release-server.yml` | `server/v*` | `signet-<os>-<arch>` CLI binaries and `sha256sums.txt` on the GitHub Release; `signetd` image tagged `vX.Y.Z`, `vX.Y`, and `latest`; Helm chart `signet` at version `X.Y.Z` | GitHub Releases; `ghcr.io/bytepunx/signetd` and `docker.io/bytepunx/signet`; `oci://ghcr.io/bytepunx/charts` | `GITHUB_TOKEN` (`packages: write`) for ghcr.io and the release; `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` for Docker Hub |
| server | `publish-server-main.yml` | push to `main`, paths `server/**` | `signetd` image tagged `main` | `ghcr.io/bytepunx/signetd`, `docker.io/bytepunx/signet` | As above |
| proto | `release-proto.yml` | `proto/v*` | BSR module labeled `vX.Y.Z`; GitHub Release | `buf.build/bytepunx/signet-proto`; GitHub Releases | `BSR_AUTH_TOKEN`; `GITHUB_TOKEN` |
| proto | `publish-proto-main.yml` | push to `main`, paths `proto/**` | BSR module at the commit | `buf.build/bytepunx/signet-proto` | `BSR_AUTH_TOKEN` |
| client-go | `release-client-go.yml` | `client-go/v*` | Go module `github.com/bytepunx/signet/client-go` at `client-go/vX.Y.Z`; GitHub Release | Go module proxy, from the tag itself | `GITHUB_TOKEN` for the release; the proxy needs none |
| client-python | `release-client-python.yml` | `client-python/v*` | wheel and sdist of `signet-client` | PyPI | Trusted publisher (OIDC) registered for `bytepunx/signet`, workflow `release-client-python.yml` |
| client-typescript | `release-client-typescript.yml` | `client-typescript/v*` | `@bytepunx/signet-client` package with provenance | npm | Trusted publisher (OIDC) registered for `bytepunx/signet`, workflow `release-client-typescript.yml` |
| client-rust | `release-client-rust.yml` | `client-rust/v*` | crate `signet-client` | crates.io | `CARGO_REGISTRY_TOKEN` |
| client-csharp | `release-client-csharp.yml` | `client-csharp/v*` | NuGet package `Signet.Client` | NuGet | Trusted publisher (OIDC) registered for `bytepunx/signet`, workflow `release-client-csharp.yml`, with `NUGET_USER` naming the account |
| client-elixir | `release-client-elixir.yml` | `client-elixir/v*` | Hex package `signet_client` | hex.pm | `HEX_API_KEY` |

Every release workflow also creates the GitHub Release; the table names the credential
only where it is not `GITHUB_TOKEN`.

Every job that generates stubs from the remote plugins passes the secret `BSR_AUTH_TOKEN`
as the environment variable `BUF_TOKEN`, which `scripts/buf-generate.sh` and `buf` read, so
the calls are authenticated and not rate limited. Those jobs are in `ci.yml`, `release-server.yml`,
`release-proto.yml`, `publish-proto-main.yml`, and the release workflows of `client-go`,
`client-python`, `client-rust`, `client-csharp`, and `client-elixir`. Only the secret is named
`BSR_AUTH_TOKEN`; `scripts/test-workflow-secrets.sh` fails when a workflow reads a secret that
`scripts/set-release-secrets.sh` does not manage.

## Versions in packages

A checked-in version field is a placeholder, never the released version. The release
workflow writes the tag's version before building:

| Component | Where the version lands at build time |
|-----------|---------------------------------------|
| server | `-ldflags "-X main.version=X.Y.Z"`, image tags, `helm package --version X.Y.Z --app-version X.Y.Z` |
| proto | The BSR label |
| client-go | The tag alone: Go reads `client-go/vX.Y.Z` as the module version |
| client-python | `pyproject.toml` `version` |
| client-typescript | `package.json` `version` (`npm version --no-git-tag-version`) |
| client-rust | `Cargo.toml` `version` |
| client-csharp | `dotnet pack -p:Version=X.Y.Z` |
| client-elixir | `mix.exs`, from `SIGNET_CLIENT_VERSION`, set by `scripts/publish-client-elixir.sh`; a project that depends on the package reads it from Hex's `hex_metadata.config`; a checkout has `0.0.0-dev` |

## What a publish depends on

Each rule below is one a release failed on. The tests named run before any tag exists.

| Component | Rule | Held by |
|-----------|------|---------|
| client-rust | The test container writes its build output to a volume outside the mounted folder, so the runner's `cargo publish` can write `client-rust/target` | `scripts/test-client-rust-mounts.sh` |
| client-python | The stubs are gitignored, and `pyproject.toml` names them as build artifacts so the sdist and wheel hold them | `scripts/check-client-python-dist.sh` |
| client-elixir | The publish script mounts the repository, since stubs come from `../proto/proto` | `scripts/test-client-elixir-mounts.sh` |
| client-typescript | Trusted publishing needs npm 11.5.1 or later; the workflow installs a pinned [npm](../tech/npm.md) | `scripts/test-release-workflows.sh` |
| client-typescript | The compiled tests and the test fixture are built into `dist`, where `npm test` runs them, so `files` in `package.json` excludes them from the package | `client-typescript/src/package.test.ts` |
| client-csharp | The workflow stops before the tests without the secret `NUGET_USER` | `scripts/test-release-workflows.sh` |

## Baseline tags

Numbering continues from the old repositories: each component's import commit carries a
baseline tag at the last version released there (`server/v0.11.0`, `proto/v0.4.0`,
`client-go/v0.7.0`, `client-python/v0.5.0`, `client-rust/v0.6.0`, `client-typescript/v0.9.0`,
`client-csharp/v0.6.0`). `client-elixir` starts at `v0.1.0` from its first release here.
The root `v*` tags of the old server repository stay in history and are not reused.

## Schema consumers

The server and every client generate stubs from `proto/proto` by directory input in their
`buf.gen.yaml`, so a schema change and its adopters land in one pull request and CI covers
them together. The BSR module exists for consumers outside this repository; a `proto/v*`
release labels the module so they can pin a version.
