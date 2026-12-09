---
id: T-0303
type: task
nature: remediation
title: Run the guard and its test as tiers, in the suite and in CI, and document both scripts
status: done
parent: S-0082
owner: alex
created: 2026-12-09T18:26:05Z
updated: 2026-12-09T18:38:39Z
transitions:
  - to: ready
    at: 2026-12-09T18:37:37Z
    by: agent-S-0082
  - to: in-progress
    at: 2026-12-09T18:37:37Z
    by: agent-S-0082
  - to: done
    at: 2026-12-09T18:38:39Z
    by: agent-S-0082
stream: S-0082
tags: [scripts, tests, ci, docs]
touches: [system-flow.yaml, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", docs/contributors/index.md]
after: [T-0301]
usage:
  source: log
  seconds: 62
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 2750
      cache_read: 749011
      cache_write: 16644
      cost: 0.169
---
# T-0303 Run the guard and its test as tiers, in the suite and in CI, and document both scripts

## Work

Add two tiers to the manifest's `tests` with `flai manifest set tests=<JSON>`, which replaces the whole list, so read the list first and send it whole:

- `story-file-merge`: runs `scripts/test-story-file-merge.sh`, paths the script, `scripts/check-story-tail.sh`, and `.gitattributes`.
- `story-file-tail`: runs `scripts/check-story-tail.sh`, paths `wip/kanban/stories/*.md` and the script, so a story's close-out runs the guard whenever its branch changes its story file. Check with `flai test` on a scratch change that the tier is selected only then, and that `scripts/test-tiers.sh` still passes.

Run `scripts/test-story-file-merge.sh` from `scripts/test.sh`, as `test-convention-merge.sh` is, and from the `check` job of `.github/workflows/system-flow-check.yml` after it. Add both scripts to the table in `scripts/README.md`, and one paragraph to the tiers section of `docs/contributors/index.md` saying what the guard refuses and why.

This waits for T-0301, which writes both scripts: a tier whose command does not exist fails `scripts/test-tiers.sh`.

## Done when

- `flai test` selects `story-file-merge` for a change to either script and `story-file-tail` for a change to a story file, and each passes.
- `scripts/test.sh` and the `check` job run `scripts/test-story-file-merge.sh`; `scripts/test-tiers.sh` passes.
- `scripts/README.md` and `docs/contributors/index.md` describe the scripts.
- `flai check --strict` and the markdown lint are clean.

## Notes
