---
id: T-0170
type: task
nature: remediation
title: Make lint-md.sh run a pinned linter in Docker over the repository's own markdown, with a test that reproduces I-0033's findings
status: done
parent: S-0045
owner: alex
created: 2026-12-07T19:15:23Z
updated: 2026-12-07T20:00:08Z
transitions:
  - to: ready
    at: 2026-12-07T19:58:25Z
    by: agent-S-0045
  - to: in-progress
    at: 2026-12-07T19:58:25Z
    by: agent-S-0045
  - to: done
    at: 2026-12-07T20:00:08Z
    by: agent-S-0045
stream: S-0045
tags: [scripts, ci]
touches: [scripts/lint-md.sh, scripts/test-lint-md.sh, design/tech/markdownlint.md, design/tech/README.md]
usage:
  source: log
  seconds: 103
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 20
      output: 5952
      cache_read: 1071735
      cache_write: 31158
      cost: 0.2809
---
# T-0170 Make lint-md.sh run a pinned linter in Docker over the repository's own markdown, with a test that reproduces I-0033's findings

## Work

- Run `markdownlint-cli2` in `scripts/lint-md.sh` from its Docker image at a pinned version, in place of `npx` at whatever version is newest. `scripts/test.sh` may need nothing beyond Docker.
- Mount the checkout read-only, so the run leaves no root-owned file in a worktree (I-0017).
- Exclude what git ignores and holds markdown: `client-elixir/deps`, `client-elixir/_build`, and `.flai-cache`, beside the exclusions there now. `markdownlint-cli2` does not read `.markdownlintignore`, so `make lint-md` fails today in a checkout with Elixir dependencies.
- Add `scripts/test-lint-md.sh`. In a throwaway folder holding a copy of the script and `.markdownlint.yaml`, it shows that the script fails on an unquoted `_build` beside another underscore (MD037) and on a bare URL (MD034), passes on a clean file, and ignores a bad file under each excluded folder.
- Record the linter and its version in `design/tech/markdownlint.md`, and list it in `design/tech/README.md`.

Waits for no task.

## Done when

- `scripts/test-lint-md.sh` passes, and fails when `scripts/lint-md.sh` is made to pass over a finding.
- `scripts/lint-md.sh` lints the same files in a checkout with `client-elixir/deps` as in one without.
- `design/tech` names the pinned version the script runs.

## Notes
