# scripts

Purpose-named shell scripts for common tasks. The `Makefile` calls these; CI calls the same ones. Each script is safe to run from any directory, prints what it does, and exits non-zero on failure.

Each test script also has a tier of its own in `system-flow.yaml`, so `flai test` and a story's close-out run it when the paths it reads change. See [Which tests a change runs](../docs/contributors/index.md#which-tests-a-change-runs).

| Script | Does |
|--------|------|
| `check.sh` | Runs `flai check --strict` on this repository |
| `test.sh` | The whole behavior suite (`make test`); needs `flai` on `PATH`; lints the markdown first, then runs the script tests and every component's test script, all of them even when one fails, and names the failed ones |
| `test-tiers.sh` | Tests which tiers of `system-flow.yaml`'s `tests` a changed path selects, with the real `flai test` in a scratch repository (I-0025); fails when a script `test.sh` runs, or a component, has no tier, when a failing script's output does not reach the report, and when a tier runs `test.sh`, whose tail loses an earlier component's cause (I-0022); needs `flai`; `test.sh` and the `check` job run it |
| `close-out.sh` | Closes a story out before review: `flai verify`, the commit, and the sync check, stopping at the first step that fails; runs as a `flai serve` job |
| `fetch.sh` | `git fetch --tags`, then `check-release-head.sh`: the first step of the publish formula |
| `check-release-head.sh` | Refuses a checkout that is not a release head: not on `main`, not containing `origin/main`, or lacking a component's `release-<name>.yml` (I-0011); fetches nothing |
| `test-check-release-head.sh` | Tests the check and `fetch.sh` against throwaway repositories with a bare origin, including the I-0011 shape; `test.sh` runs it |
| `test-set-release-secrets.sh` | Tests `set-release-secrets.sh` against a fake `gh`, offline. `check` counts organization secrets shared with the repository as present (I-0019), reports a name in neither list `missing`, and errors on a list it cannot read; `set` stores each variable's value, skips an empty one, and shows no value; `test.sh` and the `check` job of `system-flow-check.yml` run it |
| `lint-md.sh` | Lints the repository's markdown with `.markdownlint.yaml`, using the pinned [`markdownlint-cli2` image](../design/tech/markdownlint.md) with the checkout mounted read-only; leaves out the ignored folders that hold markdown, and the files flai writes in `design/issues`, `I-*.md` and `summary.md`, which flai does not lint (I-0036) (`make lint-md`); `test.sh`, the `check` job, and the `markdown` tier run it |
| `test-lint-md.sh` | Tests the script above with the real image over a scratch tree: the two findings of I-0033 (MD037, MD034) fail, a clean file passes, and neither the excluded folders nor flai's files in `design/issues` are linted (I-0036); `test.sh` and the `check` job run it |
| `set-client-python-version.sh` | Writes a release version, from a `client-python/v*` tag or a bare version, into `client-python/pyproject.toml` |
| `buf-generate.sh` | Runs `buf generate` for one component inside the pinned `bufbuild/buf` image, serves unchanged inputs from a cache the worktrees share, and retries the BSR rate limit; the test scripts of the generating components call it. The cache and the variables `BUF_TOKEN`, `BUF_GENERATE_NO_CACHE`, `BUF_GENERATE_ATTEMPTS`, and `BUF_GENERATE_RETRY_WAIT` are in the [contributors guide](../docs/contributors/index.md#stub-generation-and-the-buf-schema-registry) |
| `test-buf-generate.sh` | Tests the script above against a fake `docker` in throwaway repositories, offline: the cache, the retry, and the hint on a lasting rate limit (I-0007, I-0005); `test.sh` runs it |
| `check-server-chart.sh` | Helm lint and render checks for the server chart, inside Docker; `test-server.sh` calls it |
| `test-server.sh` | Server `go test -race`, `golangci-lint`, `make build`, stub drift, and the chart checks, inside Docker. The build writes into the container's `/tmp/bin`, not `server/bin`: the containers run as root, and root-owned output in a worktree stops its removal (I-0017) |
| `test-server-mounts.sh` | Tests `test-server.sh` against a fake `docker`: no volume is mounted inside the component folder and `make build` writes outside it (I-0017); needs `make`; `test.sh` and the `check` job run it |
| `test-proto.sh` | `buf lint` and `buf breaking` against the last `proto/v*` tag (skipped when there is none), inside Docker |
| `test-client-go.sh` | Go client stub drift, `go vet`, and `go test -race`, inside Docker |
| `test-client-python.sh` | Python client stub generation and `pytest`, inside Docker |
| `test-client-typescript.sh` | TypeScript client stub drift, `npm ci`, build, and tests, inside Docker |
| `test-client-rust.sh` | Rust client stub generation and `cargo test`, inside Docker; each checkout builds into its own directory of the `signet-client-rust-target` volume, so it never tests another's build (I-0023) |
| `check-client-python-dist.sh` | Fails when the built `signet-client` sdist or wheel in the folder given lacks the generated stubs or `signet_client`; `test-client-python.sh` and `release-client-python.yml` run it |
| `test-client-rust-mounts.sh` | Tests `test-client-rust.sh` against a fake `docker`: no volume is mounted inside the component folder, where it would leave a root-owned folder that stops `cargo publish`, and two checkouts build into different directories (I-0023); `test.sh` and the `check` job run it |
| `test-client-elixir-mounts.sh` | Tests `test-client-elixir.sh`, `publish-client-elixir.sh`, and `integration-client-elixir.sh` against a fake `docker`: every run can read `proto/proto` (I-0028) and is the caller's, and files another user left are given to the caller first (I-0017); `test.sh` and the `check` job run it |
| `test-release-workflows.sh` | Fails when `release-client-typescript.yml` publishes with an npm that cannot do trusted publishing, or `release-client-csharp.yml` does not stop early without `NUGET_USER`; `test.sh` and the `check` job run it |
| `test-client-csharp.sh` | C# client stub generation and `dotnet test`, inside Docker |
| `ensure-client-elixir-image.sh` | Builds the Elixir client's toolchain image only when it is missing or `client-elixir/Dockerfile` changed (the image label `signet.dockerfile-sha256` holds the hash); `SIGNET_REBUILD=1` forces a build |
| `test-ensure-client-elixir-image.sh` | Tests the script above against a fake `docker`: the build is skipped when the label matches and runs otherwise |
| `elixir-lock.sh` | Sourced by the three Elixir scripts, `test-client-elixir.sh`, `publish-client-elixir.sh`, and `integration-client-elixir.sh`: one run at a time per worktree, through the lock `.flai-cache/locks/client-elixir`. A dead holder's lock is taken over; a waiter gives up after `SIGNET_ELIXIR_LOCK_TIMEOUT` seconds (default 3600) |
| `elixir-container.sh` | Sourced by the same three Elixir scripts: runs the toolchain containers as the caller, with `HOME` and `HEX_HOME` under the container's `/tmp`, so `client-elixir/deps`, `_build/`, and `lib/gen/` are the caller's (I-0017). When another user owns files there, one container run as root gives them to the caller first |
| `test-elixir-lock.sh` | Tests the lock without Docker: runs started together go one after the other (I-0012), plus takeover, timeout, and release on `TERM`; `test.sh` runs it |
| `test-workflow-secrets.sh` | Fails when a workflow under `.github/workflows/` reads a secret that `set-release-secrets.sh` does not manage and that is not `GITHUB_TOKEN` (I-0006); proves it on a fixture that reads `secrets.BUF_TOKEN`; `test.sh` and the `check` job of `system-flow-check.yml` run it |
| `test-client-elixir.sh` | Ensures the Elixir client's toolchain image, then runs stub generation, compile, and `mix test` inside Docker; any other `mix` or `buf` command can be passed as arguments. A second Elixir script run in the same worktree waits for the first (`elixir-lock.sh`) |
| `publish-client-elixir.sh` | Publishes `signet_client` to hex.pm from the Elixir toolchain image with the version of a `client-elixir/v*` tag (release workflow); `--dry-run` builds the package and its docs and publishes nothing. A second Elixir script run in the same worktree waits for the first (`elixir-lock.sh`) |
| `integration.sh` | Integration tests against real adapters (`make integration`); runs every component's integration script |
| `integration-client-elixir.sh` | Ensures the Elixir client's toolchain image and runs `client-elixir/tests/integration/` inside Docker, where the real `sops` binary decrypts what `Signet.SopsEncrypt` produces. A second Elixir script run in the same worktree waits for the first (`elixir-lock.sh`) |
| `set-release-secrets.sh` | `check` (default) lists which release secrets `bytepunx/signet` has, its own or organization secrets shared with it; `set` sets them as repository secrets from environment variables of the same name (operator) |
| `protect-main.sh` | Dry run of the branch protection on `main` with the CI jobs as required checks; `--apply` sets it, `--show` prints it (operator) |
| `archive-old-repos.sh` | Dry run of pointing the three old repositories here and archiving them; `--apply` does it (operator) |
| `build-echo-images.sh` | Builds the test-only echo image of one or more clients, `ghcr.io/bytepunx/signet-echo-<language>:<tag>`; `--tag`, `--push`; the smoke-images workflow and `smoke.sh` call it |
| `smoke.sh` | Builds the echo images tagged `local` (`make smoke`), then runs the external signet-smoke-test harness when `SIGNET_SMOKE_TEST_DIR` names a checkout, or says it did not run |
| `kluster-env.sh` | Sourced by the three scripts below: the namespace, image, Helm release, secret, and trust-domain names, and `require_tool` |
| `kluster-build.sh` | The kluster `build` command: builds the `signetd` image and lists it in `FLAI_KLUSTER_IMAGES` |
| `kluster-deploy.sh` | The kluster `deploy` command: installs `server/deploy/helm/signet` into `FLAI_KLUSTER_NAMESPACE` with kluster's dev values, allowing the namespace's own `signet-admin` to run admin commands, keeping existing secrets; stops first, having applied nothing, when the cluster's API server does not answer, naming the remedy for an untrusted certificate (I-0020); `--dry-run` renders only |
| `kluster-teardown.sh` | The kluster `teardown` command: uninstalls the release and removes its leftover cluster-scoped objects |
| `test-kluster-env.sh`, `test-kluster-build.sh`, `test-kluster-deploy.sh`, `test-kluster-teardown.sh` | Test the four scripts above against fake `docker`, `helm`, and `kubectl`; the deploy test also renders the chart in the `alpine/helm` image; `test.sh` runs them |
| `kluster-needed.sh` | Says whether the branch changes anything the kluster deploy reads: `server/` but its markdown and Go tests, the four kluster scripts above, `kluster.yaml`, or the manifest's `kluster:` block; exits 0 when it does, naming the paths, 1 when it does not, and 2 when it cannot tell. A story's agent runs it before asking for a deploy (I-0027) |
| `test-kluster-needed.sh` | Tests the script above against throwaway repositories, offline, including the I-0027 shape, a branch that changes only `design/issues/` markdown; `test.sh` runs it |

Docker and network access to the Buf Schema Registry and the package registries are the only prerequisites of the component test scripts, `test-<component>.sh`. `make test-<component>` runs one of them, such as `make test-client-go`.
