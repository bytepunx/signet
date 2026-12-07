---
id: D-0052
title: "Registry settings only you can change, and which versions get published: I have updated the secret in the org"
kind: answer
sources: [TH-0054, S-0042]
topics: [release, ci, client-csharp, csharp, client-elixir, elixir, client-python, python, client-rust, rust, client-typescript, node, code, all]
paths: [scripts/test-client-rust.sh, scripts/test-client-rust-mounts.sh, client-rust/README.md, scripts/publish-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/test-client-elixir-mounts.sh, client-elixir/README.md, client-elixir/mix.exs, client-python/pyproject.toml, scripts/test-client-python.sh, scripts/check-client-python-dist.sh, ".github/workflows/release-client-python.yml", ".github/workflows/release-client-typescript.yml", ".github/workflows/release-client-csharp.yml", scripts/test-release-workflows.sh, client-typescript/package.json, client-typescript/README.md, client-csharp/README.md, scripts/test.sh, scripts/README.md, docs/operators/release.md, design/system/release.md, design/issues/summary.md, design/issues/I-0028-integration-client-elixir-sh-and-publish-client-elixir-sh-fail-at-stub.md, client-elixir/test/package_version_test.exs, design/issues/I-0032-every-client-release-but-go-failed-to-publish-because-no-check-ran-a-client-s.md, design/issues/I-0033-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md, ".github/workflows/ci.yml", ".github/workflows/system-flow-check.yml", design/tech/README.md, design/tech/npm.md, design/issues/I-0017-test-scripts-that-run-docker-leave-root-owned-files-in-the-story-worktree-so.md, design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: [S-0047]
---

# D-0052 Registry settings only you can change, and which versions get published: I have updated the secret in the org

S-0042's agent asked the operator for two registry settings, and recommended publishing new patch versions rather than the five tagged ones. alex answered TH-0054 at 2026-12-07T04:47:40Z:

```text
I have updated the secret in the org
```

The secret was `NUGET_USER`. The agent then found it as a repository secret of `bytepunx/signet`, not an organization one, with every release secret present. The versions follow the recommendation.

The trusted publishers on PyPI, npm, and nuget.org were still unconfirmed, and nothing had been published, when S-0042 was accepted. A failure at the upload on one of those three registries points to its trusted publisher.

Sources: TH-0054, S-0042 (`wip/archive/agents/S-0042.md`, Current state).
