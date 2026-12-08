---
id: T-0202
type: task
nature: improvement
title: Close I-0029 naming the fix that was already in place
status: done
parent: S-0060
owner: alex
created: 2026-12-07T23:55:01Z
updated: 2026-12-08T02:52:56Z
transitions:
  - to: ready
    at: 2026-12-08T02:52:54Z
    by: agent-S-0060
  - to: in-progress
    at: 2026-12-08T02:52:54Z
    by: agent-S-0060
  - to: done
    at: 2026-12-08T02:52:56Z
    by: agent-S-0060
stream: S-0060
tags: [flai, roles]
touches: [design/issues/I-0029-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/summary.md]
after: [T-0198]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models: []
---
# T-0202 Close I-0029 naming the fix that was already in place

## Work

It waits for T-0198 because the closing reason states what T-0198 observed.

In the story's worktree, run `flai issue close I-0029 --reason "<reason>" --commit`. The reason says:

- S-0025 fixed the cause, in the commit "fix: [S-0025] grant verify to the orchestrator role under accept_reviews".
- S-0024's close-out recorded I-0029 from a check it ran before that commit reached `main`, after I-0014 was closed.
- A flai template update may rewrite the role file and bring the finding back (D-0043).

Backquote every path in the reason.

## Done when

- I-0029 is closed with that reason, committed on the story branch.
- `design/issues/summary.md` no longer lists I-0029.

## Notes
