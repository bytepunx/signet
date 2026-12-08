---
id: T-0204
type: task
nature: improvement
title: Close I-0016 saying what the project does now and what stays flai's
status: backlog
parent: S-0052
owner: alex
created: 2026-12-07T23:55:04Z
updated: 2026-12-07T23:55:04Z
transitions: []
stream: S-0052
tags: [kluster, docs]
touches: [design/issues/I-0016-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md, design/issues/summary.md]
after: [T-0200]
---
# T-0204 Close I-0016 saying what the project does now and what stays flai's

## Work

Waits for T-0200, whose page the reason points to.

In the story's worktree, run `flai issue close I-0016 --reason "<text>" --commit`. The reason says:

- main's `kluster:` block has named build, deploy, and teardown since S-0035, so the first-deploy case cannot recur here;
- what T-0195 found about a block change on a branch;
- `docs/operators/kluster.md` says how to try such a change by hand;
- reading the block from the checkout being deployed is a flai change, which belongs to system-flow.

Close it only if the operator took this solution on the plan thread, or finalized the story without naming another.

## Done when

- I-0016 is closed with that reason, `design/issues/summary.md` no longer lists it as open, and both are committed on the story branch.

## Notes
