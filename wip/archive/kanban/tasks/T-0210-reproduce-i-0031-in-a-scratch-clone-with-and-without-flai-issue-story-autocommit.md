---
id: T-0210
type: task
nature: research
title: Reproduce I-0031 in a scratch clone, with and without flai issue story --autocommit
status: done
parent: S-0061
owner: alex
created: 2026-12-07T23:55:12Z
updated: 2026-12-08T03:14:26Z
transitions:
  - to: ready
    at: 2026-12-08T03:13:47Z
    by: agent-S-0061
  - to: in-progress
    at: 2026-12-08T03:13:48Z
    by: agent-S-0061
  - to: done
    at: 2026-12-08T03:14:26Z
    by: agent-S-0061
stream: S-0061
tags: [flai, issues]
usage:
  source: log
  seconds: 38
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 2894
      cache_read: 484957
      cache_write: 14617
      cost: 0.1359
---
# T-0210 Reproduce I-0031 in a scratch clone, with and without flai issue story --autocommit

## Work

Work in a scratch clone of this repository, outside the worktree, never on the real board. Unset `FLAI_STORY` and `FLAI_AGENT` there, so that `--commit` resolves the scratch story from its branch.

1. Record an issue and make its story with `flai issue story`, both without `--autocommit`. Check the story's branch out in a worktree of the clone and run `flai issue close <id> --reason "scratch" --commit` there.
2. Do the same with a second issue, giving `flai issue story` `--autocommit`.

Note the host's `flai version` and both results in the narrative. This task runs first: the rule the next task writes states what it shows. No test is added, since no test tier here covers flai (D-0045).

## Done when

- The narrative says whether the first case still fails with `not found`, and what the second case did.
- The scratch clone is removed, and this project gained no item or issue from the reproduction.

## Notes
