---
id: T-0126
type: task
nature: improvement
title: Close I-0008 with the commit that fixed it
status: backlog
parent: S-0024
owner: alex
created: 2026-12-06T08:31:08Z
updated: 2026-12-06T08:31:08Z
transitions: []
stream: S-0024
tags: [flai, issue]
touches: [design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md, design/issues/summary.md]
after: [T-0124]
---
# T-0126 Close I-0008 with the commit that fixed it

## Work

Waits for T-0124, whose evidence the closing reason cites. Run `flai issue close I-0008 --reason "<reason>"`, the reason saying that the four role files under `design/workflows/roles/` were missing from the project, that commit 8e371d0 added them with `flai upgrade`'s template update, and that `flai check` no longer reports `roles.baseline` (T-0124). Then confirm `design/issues/summary.md` lists I-0008 as closed and that `flai check --strict` has no finding on the issue.

## Done when

- `design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md` is closed with the reason, which names 8e371d0.
- `design/issues/summary.md` shows I-0008 closed.

## Notes
