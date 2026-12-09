---
id: T-0301
type: task
nature: remediation
title: Refuse a story branch that changes the end of its own story file, with scripts/check-story-tail.sh
status: done
parent: S-0082
owner: alex
created: 2026-12-09T18:25:59Z
updated: 2026-12-09T18:37:34Z
transitions:
  - to: ready
    at: 2026-12-09T18:36:48Z
    by: agent-S-0082
  - to: in-progress
    at: 2026-12-09T18:36:48Z
    by: agent-S-0082
  - to: done
    at: 2026-12-09T18:37:34Z
    by: agent-S-0082
stream: S-0082
tags: [scripts, tests, git, story-file, close-out]
touches: [scripts/check-story-tail.sh, scripts/test-story-file-merge.sh]
after: [T-0299]
usage:
  source: log
  seconds: 46
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 9
      output: 2044
      cache_read: 556562
      cache_write: 12368
      cost: 0.1256
---
# T-0301 Refuse a story branch that changes the end of its own story file, with scripts/check-story-tail.sh

## Work

Write `scripts/check-story-tail.sh`, POSIX `sh` under `set -eu`, run in a story's worktree. It takes the story from `CLOSE_OUT_STORY`, which `flai verify` sets for a tier, else from the branch name `story/S-nnnn`; on any other branch, or with no story file, it passes and says so. It finds the story's file under `wip/kanban/stories/`, takes the merge base of `HEAD` and `main`, and reads `git diff -U0` of the file between them. It fails when a changed hunk reaches the file's last line in `HEAD`, which is a branch appending after the `moved to in-progress` lines flai writes at the end of `## Notes` (I-0060). The failure names the file, the lines, and the fix: move the text directly under `## Notes`, above `### Planning`, in the commit that added it, as `design/conventions/work-management.md` says. A change elsewhere in the file, such as a ticked criterion, a widened touch, or a section above `### Planning`, passes.

Extend `scripts/test-story-file-merge.sh`, from T-0299, to run the guard in its scratch repository on both branches: it fails the branch that appends after `### Planning` and passes the one with its section above it, and it passes a branch that changes only front matter and a criterion. It checks the guard on a branch that deleted the end of the file, and on a repository with no `main` to compare to, which it leaves alone.

This task waits for T-0299: both write `scripts/test-story-file-merge.sh`, and the guard is tested against the cases T-0299 pins.

## Done when

- `scripts/check-story-tail.sh` exits 1 on the tail append of T-0299's first case, naming the file and the fix, and exits 0 on its second case.
- `scripts/test-story-file-merge.sh` runs both and exits 0.
- `flai check --strict` and the markdown lint are clean for the files the task changes.

## Notes
