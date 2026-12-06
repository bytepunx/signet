---
id: T-0106
type: task
nature: remediation
title: Test that every secret a workflow reads is one set-release-secrets.sh manages
status: done
parent: S-0028
owner: alex
created: 2026-11-29T13:33:20Z
updated: 2026-12-06T08:46:58Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:02Z
    by: agent-S-0028
  - to: in-progress
    at: 2026-12-06T08:31:02Z
    by: agent-S-0028
  - to: done
    at: 2026-12-06T08:46:58Z
    by: agent-S-0028
stream: S-0028
tags: [ci]
touches: [scripts/test-workflow-secrets.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml"]
usage:
  source: log
  seconds: 956
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 613
      cache_read: 383029
      cache_write: 8736
      cost: 0.0794
---
# T-0106 Test that every secret a workflow reads is one set-release-secrets.sh manages

## Work

This is the test that reproduces I-0006. Commit `970e598` fixed the name in the workflows outside a story, so nothing yet stops it coming back. It waits for no other task.

- Write `scripts/test-workflow-secrets.sh`, POSIX `sh` under `set -eu`, quoted for zsh and bash, in the style of `scripts/test-ensure-client-elixir-image.sh`. It needs no Docker, no network, and no `gh`.
- It collects every `secrets.NAME` the files under `.github/workflows/` read, and fails, naming the file and the name, when one is neither `GITHUB_TOKEN` nor in the `SECRETS` list of `scripts/set-release-secrets.sh`. Read the list from that script: do not copy it.
- Prove it reproduces the defect: run the same check on a fixture workflow in a temporary directory that reads `secrets.BUF_TOKEN`, and require it to fail.
- Run it from `scripts/test.sh`, add its row to `scripts/README.md`, and add a step to the `check` job of `.github/workflows/system-flow-check.yml`, which is already a required check on `main` and runs on every pull request, whatever paths it changes.

## Done when

- `scripts/test-workflow-secrets.sh` passes on the repository's workflows and fails on the fixture that reads `secrets.BUF_TOKEN`.
- `scripts/test.sh` runs it, `scripts/README.md` lists it, and the `check` job of `system-flow-check.yml` runs it.

## Notes
