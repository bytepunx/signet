---
title: Contributors guide
updated: 2026-12-08
status: active
---

# signet for contributors

signet is one mono-repo of eight components. Each is a folder with its own build, and each has a `make` target that runs its tests the same way CI does. Docker, plus network access to the Buf Schema Registry and the package registries, are the only prerequisites of a component's tests; each runs its toolchain in a container.

Run `make test` for every component, or `make test-<component>` for one. `make test` also needs `flai` on `PATH`: install it with `go install github.com/bytepunx/system-flow/flai@latest`, as CI does. [`scripts/README.md`](../../scripts/README.md) lists every script.

## Components

| Component | What it is | Build and test | More |
|-----------|-----------|----------------|------|
| `server/` | `signetd` and the `signet` CLI, in Go | `make test-server`: `go test -race`, `golangci-lint`, build, stub drift, Helm chart checks. From `server/`, `make build`, `make test`, `make lint` | [README](../../server/README.md) |
| `proto/` | The gRPC schema and buf configuration, no generated code | `make test-proto`: `buf lint`, and `buf breaking` against the last `proto/v*` tag | [README](../../proto/README.md) |
| `client-go/` | Go client | `make test-client-go`: stub drift, `go vet`, `go test -race` | [README](../../client-go/README.md) |
| `client-python/` | Python client | `make test-client-python`: stub generation, `pytest` | [README](../../client-python/README.md) |
| `client-typescript/` | TypeScript client for Node | `make test-client-typescript`: stub drift, `npm ci`, build, tests | [README](../../client-typescript/README.md) |
| `client-rust/` | Rust client | `make test-client-rust`: stub generation, `cargo test` | [README](../../client-rust/README.md) |
| `client-csharp/` | C# client | `make test-client-csharp`: stub generation, `dotnet test` | [README](../../client-csharp/README.md) |
| `client-elixir/` | Elixir client | `make test-client-elixir`: builds the toolchain image once, then stub generation, compile, `mix test` | [README](../../client-elixir/README.md) |

## The Rust build volume

`scripts/test-client-rust.sh` keeps its build output in the Docker volume `signet-client-rust-target`, with a directory for each checkout. A worktree therefore never tests another's build. The downloaded crates stay shared, in `signet-client-rust-cargo`.

- The first run in a new worktree builds the dependencies afresh.
- The directory of a removed worktree stays in the volume.
- To reclaim the space, remove the volume while no Rust test runs. This also removes the output of the old shared directory. The next run in each checkout builds afresh.

```bash
docker volume rm signet-client-rust-target
```

## Which tests a change runs

`flai test` and a story's close-out run only the tiers that the changed paths select. The tiers are the `tests` list in `system-flow.yaml`: the markdown lint, one for each test script, and one for each component. `make test` still runs the whole suite.

```bash
flai test                          # what this checkout changed against main
flai test client-typescript/src    # the tiers these paths select
flai test --all                    # every tier
```

- A lone argument that names a tier runs that tier alone. `flai test proto` does not run the server or the clients, though a changed file under `proto/proto/` does.
- A change that no tier selects runs no test, such as to `Makefile` or `kluster.yaml` alone.
- A new test script or component needs a tier. A component's tier takes the component's name. Add it with `flai manifest set tests=<JSON>`, which replaces the whole list. `scripts/test-tiers.sh` fails when a script that `test.sh` runs, or a component, has no tier.
- No tier runs `scripts/test.sh`. A failing tier's report holds only the tail of its output, so one tier over the whole suite loses why an earlier component failed (I-0022). `scripts/test-tiers.sh` fails when a tier runs it, or when a failing script's output does not reach the report.
- The `story-file-tail` tier runs `scripts/check-story-tail.sh` when a branch changes a story file. It refuses a branch whose own change to its story file reaches the file's last line. Each send-back from review appends a `moved to in-progress` line there in the main checkout, so text the branch wrote at the end of the file conflicts at the next acceptance (I-0060). Put a section you add to Notes directly under `## Notes`, above `### Planning`, in the commit that added it. `scripts/test-story-file-merge.sh` reproduces the conflict and tests the guard.

## Schema changes

Every component builds against `proto/`. After you change a `.proto` file, regenerate the stubs of each component that commits them (`scripts/buf-generate.sh <component>`); the test scripts of `server/`, `client-go/`, and `client-typescript/` fail when the committed stubs have drifted.

### Stub generation and the Buf Schema Registry

The server and every client but Elixir generate with remote plugins, which run on the Buf Schema Registry (BSR). The BSR rate limits anonymous calls. `scripts/buf-generate.sh` calls it as little as it can.

**Cache.** The output of a run that passed is kept in `signet-buf-generate/` inside the git common directory, which every worktree shares. A later run with unchanged inputs uses it, with no Docker and no BSR call, and says so. The inputs are the `buf` image, the component, the arguments, the template, `proto/buf.yaml`, `proto/buf.lock`, and every file under `proto/proto/`.

These runs are never cached:

- a run with arguments other than `--template <file>`
- a template with an input other than `../proto/proto`, or with an `out` folder outside the component
- a checkout where git or a SHA-256 tool is missing

A plugin that the BSR publishes again at the same pinned version does not change the cache key. CI starts with an empty cache. To generate afresh here, set `BUF_GENERATE_NO_CACHE=1`, or clear the cache:

```bash
rm -rf "$(git rev-parse --git-common-dir)/signet-buf-generate"
```

**Settings.** All are environment variables.

| Variable | Default | Does |
|----------|---------|------|
| `BUF_TOKEN` | unset | A BSR token. Calls are authenticated, which lifts the anonymous rate limit. CI sets it from the GitHub Actions secret `BSR_AUTH_TOKEN` |
| `BUF_GENERATE_NO_CACHE` | unset | `1` neither reads nor writes the cache |
| `BUF_GENERATE_ATTEMPTS` | `3` | Calls in all while the BSR rate limits them |
| `BUF_GENERATE_RETRY_WAIT` | `20` | Seconds before the second call, doubling after each |

Set `BUF_TOKEN` in the environment of whatever runs the tests: your shell, and `flai serve`, which runs a story's close-out. Never commit a token.

**`resource_exhausted: too many requests`.** The script has already retried. Set `BUF_TOKEN` if it is not set. Otherwise wait and run again. Any other failure is not retried.

## Git hooks

From `server/`, `make install-hooks` points git at `server/githooks`. Its pre-commit hook runs `gofmt` and `golangci-lint` on `server/` before each commit, the same checks as CI's Lint job. Skip it once with `git commit --no-verify`.

## Convention files

The files in `design/conventions/` merge by union ([ADR-0005](../../design/adrs/0005-the-convention-files-merge-by-union-so-two-stories-project-rules-never-conflict.md)). Two branches that each add a project rule merge with no conflict. Two edits of the same lines do not conflict either. After a merge or rebase that brings `main`'s changes to a convention file you also changed, read the file:

- Each rule from `main` (`git show main:<path>`) and each of your own is whole.
- A first or last line that two rules shared is there only once. Put it back in the rule that lost it.
- A rule that both sides reworded is there in both wordings. Keep one.
- The front matter holds one `updated` line.

Accepting a story merges its branch, and union applies there too. When `main` changed one of the story's convention files after the branch's last sync, read that file after you accept.

`.gitattributes` comes from the template. When `flai upgrade` reports it as a conflict, keep the project's file, or carry the `design/conventions/*.md merge=union` line over.

## Design and work

The design is in [`design/system/`](../../design/system/overview.md). Work items, the board, and agent narratives are under `wip/`; `make check` validates the whole repository and `make lint-md` lints the markdown.

A story whose branch changes markdown runs the `markdown` tier at its close-out, so a finding stops it before it reaches `main`. `make test` lints the markdown too. The `system-flow check` workflow runs the same `scripts/lint-md.sh`, on a [pinned linter](../../design/tech/markdownlint.md) in Docker. Put paths, URLs, and names with underscores in backticks. The lint leaves out the files that `flai issue` writes in `design/issues`, `I-*.md` and `summary.md`, so the text of an issue cannot fail it.
