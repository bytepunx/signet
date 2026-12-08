---
id: T-0212
type: task
nature: improvement
title: Add the project rule that keeps a remediated issue on main
status: done
parent: S-0061
owner: alex
created: 2026-12-07T23:55:16Z
updated: 2026-12-08T03:14:59Z
transitions:
  - to: ready
    at: 2026-12-08T03:14:41Z
    by: agent-S-0061
  - to: in-progress
    at: 2026-12-08T03:14:42Z
    by: agent-S-0061
  - to: done
    at: 2026-12-08T03:14:59Z
    by: agent-S-0061
stream: S-0061
tags: [docs, issues]
touches: [design/conventions/work-management.md]
after: [T-0210]
usage:
  source: log
  seconds: 17
  estimated: true
  priced_by: estimate
  models:
    - model: claude-sonnet-5-5
      input: 6
      output: 24
      cache_read: 267683
      cache_write: 5977
      cost: 0.0768
---
# T-0212 Add the project rule that keeps a remediated issue on main

## Work

Add two rules under `## Project additions` in `design/conventions/work-management.md`, naming I-0031, and bump its `updated`.

- Whoever runs `flai issue story` in the main checkout gives it `--autocommit`, so the story and the issue it names are on main before the story's branch is cut.
- When `flai issue close` in a story's worktree answers `I-nnnn not found`: if main has committed the file since, run `flai stream sync`. If the main checkout holds it uncommitted, commit a byte-identical copy on the branch, then close it, and leave the main checkout's copy alone until acceptance (D-0051).

It waits for T-0210, which shows whether each rule holds on the host's flai. If flai now closes the issue in the first case, write no rule and cancel this task, saying why in the narrative.

## Done when

- The project additions hold both rules, and nothing above the baseline marker changed.
- `flai test design/conventions/work-management.md` passes.

## Notes
