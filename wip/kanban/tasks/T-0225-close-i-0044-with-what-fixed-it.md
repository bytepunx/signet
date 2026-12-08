---
id: T-0225
type: task
nature: improvement
title: Close I-0044 with what fixed it
status: backlog
parent: S-0064
owner: alex
created: 2026-12-08T03:48:56Z
updated: 2026-12-08T03:48:56Z
transitions: []
stream: S-0064
tags: [conventions]
touches: [design/issues/I-0044-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md, design/issues/summary.md]
after: [T-0223, T-0224]
---
# T-0225 Close I-0044 with what fixed it

## Work

Run `flai issue close I-0044 --reason` in the story's worktree, saying that the convention files merge by union, and naming the ADR and `scripts/test-convention-merge.sh`.

It waits for T-0223, which makes the test run on a change, and for T-0224, whose ADR the reason names.

## Done when

- I-0044 is closed with that reason, and `design/issues/summary.md` agrees.

## Notes
