---
id: T-0175
type: task
nature: remediation
title: The markdown lint leaves out the files flai writes in design/issues
status: done
parent: S-0046
owner: alex
created: 2026-12-07T20:20:38Z
updated: 2026-12-07T23:11:42Z
transitions:
  - to: ready
    at: 2026-12-07T23:09:38Z
    by: agent-S-0046
  - to: in-progress
    at: 2026-12-07T23:09:38Z
    by: agent-S-0046
  - to: done
    at: 2026-12-07T23:11:42Z
    by: agent-S-0046
stream: S-0046
tags: [ci, scripts, docs]
touches: [scripts/lint-md.sh, scripts/test-lint-md.sh, scripts/README.md, design/tech/markdownlint.md, docs/contributors/index.md]
usage:
  source: log
  seconds: 124
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 25
      output: 7529
      cache_read: 1205800
      cache_write: 62408
      cost: 0.4326
---
# T-0175 The markdown lint leaves out the files flai writes in design/issues

## Work

Build the solution the plan's thread on S-0046 settles. This task is written for the recommended one. Rewrite it first if the thread settles another.

- First reproduce I-0036 once in a scratch clone: `flai issue new` with a bare URL in `--note`, then `scripts/lint-md.sh` fails with MD034 (D-0045).
- `scripts/lint-md.sh` leaves out `design/issues/I-*.md` and `design/issues/summary.md`, the files flai writes. `design/issues/README.md` stays linted, and so does everything else.
- `scripts/test-lint-md.sh` reproduces the cause: a bare URL (MD034) and an unquoted underscore pair (MD037) in an issue file and in `summary.md` pass, and the same lines elsewhere still fail. Its two failing cases write `design/issues/bad.md` today: keep them failing, in a file flai does not write.
- Say what the lint leaves out, and why, in `design/tech/markdownlint.md` and `scripts/README.md`. In `docs/contributors/index.md`, drop the rule that the notes of an issue need backticks for the lint.

These go in one commit, because the documents describe the change.

## Done when

- A file that `flai issue new` writes with a bare URL in its note passes `scripts/lint-md.sh` in a scratch clone.
- `scripts/test-lint-md.sh` passes, and fails against the script as it was before this task.
- `scripts/lint-md.sh` passes on the repository.
- The three documents say what the script now does.

## Notes
