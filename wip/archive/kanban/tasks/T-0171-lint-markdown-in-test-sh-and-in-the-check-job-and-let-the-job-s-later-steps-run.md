---
id: T-0171
type: task
nature: remediation
title: Lint markdown in test.sh and in the check job, and let the job's later steps run when the lint fails
status: done
parent: S-0045
owner: alex
created: 2026-12-07T19:15:28Z
updated: 2026-12-07T20:01:22Z
transitions:
  - to: ready
    at: 2026-12-07T20:00:10Z
    by: agent-S-0045
  - to: in-progress
    at: 2026-12-07T20:00:10Z
    by: agent-S-0045
  - to: done
    at: 2026-12-07T20:01:22Z
    by: agent-S-0045
stream: S-0045
tags: [scripts, ci]
touches: [scripts/test.sh, ".github/workflows/system-flow-check.yml", scripts/README.md, docs/contributors/index.md, design/tech/markdownlint.md]
after: [T-0169, T-0170]
usage:
  source: log
  seconds: 72
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 16
      output: 5320
      cache_read: 880560
      cache_write: 28065
      cost: 0.2438
---
# T-0171 Lint markdown in test.sh and in the check job, and let the job's later steps run when the lint fails

## Work

- Run `scripts/test-lint-md.sh` and `scripts/lint-md.sh` from `scripts/test.sh`, early, since they take seconds. This is what stops a bad line before it reaches main: `system-flow.yaml` declares no tests, so a story's close-out runs `test.sh` alone, and today nothing there lints markdown.
- In `system-flow-check.yml`, replace the `markdownlint-cli2-action` step with `scripts/lint-md.sh`, so CI and the close-out run one linter at one version over one file list.
- Run each later step of that job even when an earlier check failed, such as with `if: ${{ !cancelled() }}`, so one finding no longer hides the others. The job still fails.
- Say in `scripts/README.md` and `docs/contributors/index.md` that `test.sh` lints the markdown and how the script runs.
- S-0043 changes `test.sh` and the same workflow. Keep its additions if it is accepted first.

Waits for T-0169, since `test.sh` fails while the two findings stand, and for T-0170, whose scripts it runs.

## Done when

- `scripts/test.sh` runs both lint scripts, names each when it fails, and passes on the branch.
- A bare URL added to a file under `design/issues` makes `test.sh` fail naming `lint-md`.
- The workflow runs the same script, and its later steps do not depend on the lint passing.

## Notes
