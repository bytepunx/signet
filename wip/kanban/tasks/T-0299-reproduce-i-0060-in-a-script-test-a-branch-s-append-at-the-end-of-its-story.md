---
id: T-0299
type: task
nature: remediation
title: "Reproduce I-0060 in a script test: a branch's append at the end of its story file conflicts with a send-back line, a section above Planning does not"
status: done
parent: S-0082
owner: alex
created: 2026-12-09T18:25:52Z
updated: 2026-12-09T18:36:44Z
transitions:
  - to: ready
    at: 2026-12-09T18:36:09Z
    by: agent-S-0082
  - to: in-progress
    at: 2026-12-09T18:36:09Z
    by: agent-S-0082
  - to: done
    at: 2026-12-09T18:36:44Z
    by: agent-S-0082
stream: S-0082
tags: [scripts, tests, git, story-file]
touches: [scripts/test-story-file-merge.sh]
usage:
  source: log
  seconds: 35
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 2277
      cache_read: 620192
      cache_write: 13782
      cost: 0.1399
---
# T-0299 Reproduce I-0060 in a script test: a branch's append at the end of its story file conflicts with a send-back line, a section above Planning does not

## Work

Write `scripts/test-story-file-merge.sh` first, POSIX `sh` under `set -eu`, in the shape of `scripts/test-convention-merge.sh`: a scratch repository cut off from the caller's git state and configuration, with a copy of the real `.gitattributes`, and a story file of the layout flai writes: front matter, `## Goal`, `## Acceptance criteria`, `## Tasks`, and `## Notes` ending in a `### Planning` section.

Reproduce the shape of S-0079 in I-0060. Main appends one `- <ts>: moved to in-progress: ...` line at the end of the file's `## Notes`, as a send-back does. A branch adds its own Notes text in one of two places:

1. After `### Planning`, at the end of the file. A rebase onto main and a trial merge (`git merge-tree --write-tree`) both conflict. The test asserts the conflict, so it fails if git or `.gitattributes` ever stops causing it. This is the cause I-0060 describes.
2. Directly under `## Notes`, above `### Planning`, as the rule in `design/conventions/work-management.md` says. Both merges are clean and the result holds the section and the send-back line, each whole.

Add a case for two send-back lines appended by main in turn, since S-0079 was sent back seven times, and check that the branch with its section above `### Planning` still rebases clean.

Needs git 2.38 or later; it needs no `flai` and no Docker. Print one line on success.

The guard comes in the next task: this one only pins the cause, so it passes on its own.

## Done when

- `scripts/test-story-file-merge.sh` exits 0 and prints one line saying what it showed.
- It fails, naming the case, when a tail append no longer conflicts or when a section above `### Planning` conflicts.
- `flai check --strict` and the markdown lint are clean for the files the task changes.

## Notes
