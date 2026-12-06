---
id: T-0142
type: task
nature: remediation
title: Count organization secrets shared with the repository in set-release-secrets.sh check, with a test and the docs
status: done
parent: S-0040
owner: alex
created: 2026-12-06T21:38:54Z
updated: 2026-12-06T23:21:22Z
transitions:
  - to: ready
    at: 2026-12-06T23:20:18Z
    by: agent-S-0040
  - to: in-progress
    at: 2026-12-06T23:20:18Z
    by: agent-S-0040
  - to: done
    at: 2026-12-06T23:21:22Z
    by: agent-S-0040
stream: S-0040
tags: [release, scripts]
touches: [scripts/set-release-secrets.sh, scripts/test-set-release-secrets.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", docs/operators/release.md, design/system/release.md]
usage:
  source: log
  seconds: 64
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 10
      output: 2882
      cache_read: 680757
      cache_write: 15638
      cost: 0.157
---
# T-0142 Count organization secrets shared with the repository in set-release-secrets.sh check, with a test and the docs

## Work

First layer: waits for no task.

- In `scripts/set-release-secrets.sh`, make `check` read two lists of names: the repository's own, from `gh secret list`, and the organization's secrets shared with it, from `gh api --paginate repos/$REPO/actions/organization-secrets`. A name in either list is present. Say in the line which list holds an organization secret.
- When either call fails, exit non-zero with an error that names the call. Never print `missing` from a partial list.
- Keep the `SECRETS="..."` line as it is: `scripts/test-workflow-secrets.sh` reads it. Leave `set` as it is: T-0146 fixes it.
- Add `scripts/test-set-release-secrets.sh`, which runs `check` against a fake `gh` on `PATH`, with no network and no real `gh`. Cases: every name shared from the organization only; names split between the two lists; a name in neither; the organization call failing.
- Run the test from `scripts/test.sh` and from the `check` job of `.github/workflows/system-flow-check.yml`.
- In the same commit, update the rows of `scripts/README.md`, the credentials section of `docs/operators/release.md`, and the Components section of `design/system/release.md`: a secret may be the repository's own or an organization secret shared with it, and `check` counts both.

## Done when

- [ ] `scripts/test-set-release-secrets.sh` passes, and its organization-only case fails against the script as it was before the change
- [ ] A name in neither list is reported `missing` and `check` exits non-zero
- [ ] A failing organization call exits non-zero and prints no `missing` line
- [ ] `scripts/test.sh` and `system-flow-check.yml` run the new test, and `scripts/test-workflow-secrets.sh` still passes
- [ ] `scripts/README.md`, `docs/operators/release.md`, and `design/system/release.md` say that `check` counts organization secrets

## Notes
