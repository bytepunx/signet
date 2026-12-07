---
id: T-0177
type: task
nature: feature
title: Leave the git-ignored .cache folder out of the markdown lint
status: done
parent: S-0044
owner: alex
created: 2026-12-07T20:35:28Z
updated: 2026-12-07T20:36:08Z
transitions:
  - to: ready
    at: 2026-12-07T20:35:30Z
    by: agent-S-0044
  - to: in-progress
    at: 2026-12-07T20:35:30Z
    by: agent-S-0044
  - to: done
    at: 2026-12-07T20:36:08Z
    by: agent-S-0044
stream: S-0044
tags: []
touches: [scripts/lint-md.sh, scripts/test-lint-md.sh]
usage:
  source: log
  seconds: 38
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 3189
      cache_read: 758766
      cache_write: 15922
      cost: 0.1693
---

# T-0177 Leave the git-ignored .cache folder out of the markdown lint

## Work

`scripts/lint-md.sh` lints `.cache/`, which git ignores and where the C# tests keep NuGet
packages with their READMEs. A second test run in any checkout then fails. This story's
close-out cannot pass without the fix. It waits for no other task.

## Done when

- `scripts/test-lint-md.sh` puts a bad file under `.cache/` and the lint passes.
- `scripts/lint-md.sh` passes in this worktree.

## Notes
