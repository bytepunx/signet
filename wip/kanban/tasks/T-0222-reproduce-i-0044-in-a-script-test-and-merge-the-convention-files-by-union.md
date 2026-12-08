---
id: T-0222
type: task
nature: improvement
title: Reproduce I-0044 in a script test and merge the convention files by union
status: done
parent: S-0064
owner: alex
created: 2026-12-08T03:48:45Z
updated: 2026-12-08T03:53:37Z
transitions:
  - to: ready
    at: 2026-12-08T03:51:25Z
    by: agent-S-0064
  - to: in-progress
    at: 2026-12-08T03:51:25Z
    by: agent-S-0064
  - to: done
    at: 2026-12-08T03:53:37Z
    by: agent-S-0064
stream: S-0064
tags: [conventions, git]
touches: [".gitattributes", scripts/test-convention-merge.sh]
usage:
  source: log
  seconds: 132
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 29
      output: 11337
      cache_read: 1408310
      cache_write: 68802
      cost: 0.5054
---
# T-0222 Reproduce I-0044 in a script test and merge the convention files by union

## Work

Write `scripts/test-convention-merge.sh` first, POSIX `sh` under `set -eu`. It builds a scratch repository, cut off from the caller's git state and configuration as `scripts/test-tiers.sh` does, with a copy of the real `.gitattributes` and a convention file ending in `## Project additions`. Two branches each append a rule there and set `updated` to the same date, which is the shape of S-0059 and S-0061 in I-0044. Run it and see it fail with a conflict.

Then add `design/conventions/*.md merge=union` to `.gitattributes`, below the `CHANGELOG.md` line that already merges that way.

The test checks both a rebase, which `flai stream sync` runs, and `git merge-tree --write-tree`, which a trial merge runs. Cases:

- two appended rules, with nested bullets and one sub-line that is the same in both: the merge is clean, and each rule stays whole and in one piece
- the same on a file that already holds a rule
- the two sides set `updated` to different dates: record what union does with the front matter, and whether `flai check` reports it

The planner could not run this, because `flai guard` refuses it a scratch repository. If union interleaves the two rules, or leaves a front matter that nothing reports, do not work around it: ask on a thread on S-0064 with what the test showed.

The task waits for none.

## Done when

- `scripts/test-convention-merge.sh` fails without the attribute and passes with it.
- Both appended rules survive whole, in a rebase and in a trial merge.
- What happens to two different `updated` dates is written in the task's `## Notes`.

## Notes

Run with `main`'s `.gitattributes`, the test fails with a conflict in all six cases. With the attribute it passes. Union merges two appended rules with no conflict, in a rebase and in `git merge-tree --write-tree`. Rules that differ at both ends stay whole, though they share a sub-line in the middle.

- Different `updated` dates: both lines stay in the front matter. `flai check` reports it as an error, `conventions.front-matter`.
- Two appended rules ending with the same line: the line stays once, under the second rule, so the first loses it. Nothing reports it.
- Two appended rules starting with the same line: it stays once, so the two read as one rule. Nothing reports it.
- One rule reworded by both: both wordings stay. Nothing reports it.

"Both appended rules survive whole" therefore holds only for rules that differ in their first and last lines. Asked on TH-0086 whether to keep union.
