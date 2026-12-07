---
title: markdownlint-cli2
updated: 2026-12-07
status: active
topics: [ci, testing]
---

# markdownlint-cli2

| | |
|---|---|
| Version | 0.24.2 (markdownlint 0.42.2), as the `davidanson/markdownlint-cli2` image in `scripts/lint-md.sh` |
| Used in | `scripts/lint-md.sh`, over the repository's markdown with `.markdownlint.yaml`: `make lint-md`, `scripts/test.sh`, the `check` job of `system-flow-check.yml`, and the `markdown` tier of `system-flow.yaml`, which `flai test` and a story's close-out run when a markdown file, `.markdownlint.yaml`, or the script changes. `scripts/test.sh` and the `check` job also run `scripts/test-lint-md.sh` |

## Why

It lints markdown against the rules in `.markdownlint.yaml`, which follow the documentation
standard. The version is pinned so that a new release of the linter never fails a branch
unasked. It runs from its Docker image, so the host needs no Node.

The linter reads neither `.gitignore` nor `.markdownlintignore`. `scripts/lint-md.sh`
therefore names each folder it leaves out: `node_modules`, `testdata`, `bin/`,
`client-elixir/deps`, `client-elixir/_build`, and `.flai-cache`. A new ignored folder that
holds markdown is added there.

## Considered

- `npx markdownlint-cli2`: needs Node on the host and runs the newest release.
- `DavidAnson/markdownlint-cli2-action`: runs in CI only, so a developer's run could differ.
