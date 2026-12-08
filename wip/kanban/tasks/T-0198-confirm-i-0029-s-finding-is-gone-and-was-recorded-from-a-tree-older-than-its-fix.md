---
id: T-0198
type: task
nature: research
title: Confirm I-0029's finding is gone and was recorded from a tree older than its fix
status: done
parent: S-0060
owner: alex
created: 2026-12-07T23:54:57Z
updated: 2026-12-08T02:52:49Z
transitions:
  - to: ready
    at: 2026-12-08T02:51:52Z
    by: agent-S-0060
  - to: in-progress
    at: 2026-12-08T02:51:52Z
    by: agent-S-0060
  - to: done
    at: 2026-12-08T02:52:49Z
    by: agent-S-0060
stream: S-0060
tags: [flai, roles]
touches: [wip/kanban/stories/S-0060-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
usage:
  source: log
  seconds: 57
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 18
      output: 3529
      cache_read: 877577
      cache_write: 32000
      cost: 0.2452
---
# T-0198 Confirm I-0029's finding is gone and was recorded from a tree older than its fix

## Work

I-0029 has one instance: S-0024's close-out at 2026-12-06T23:16:10Z, naming `mcp__flai__verify` in `design/workflows/roles/orchestrator.md`. That is the cause of I-0014, which S-0025 fixed. Change no code and add no repository test, as D-0045 records.

1. Confirm the `orchestration.permissions.accept_reviews` rule of the role file grants `verify`, and that `flai check` in the story's worktree reports no `roles.definition` finding.
2. Reproduce the finding once in a scratch copy under the worktree's git-ignored `bin/S-0060/`: remove `verify` from that rule, run `flai check`, restore it, run `flai check` again, then delete the copy.
3. Confirm the timing. The commit "fix: [S-0025] grant verify to the orchestrator role under accept_reviews" reached `main` with S-0025's acceptance at 2026-12-06T23:14:23Z. The run that recorded I-0029 started its check at 23:10:43Z on base `528fb2a`, which lacks the fix. Its record is `.flai-cache/verify/S-0024/86d41ed40f2db69c8bf9ef13fb95e54cdd00259b.json` in the main checkout.
4. Confirm each open story branch holds the grant, or lacks it only until its next sync.
5. Write what you observed under an `### Evidence` heading in the story's Notes.

If `flai check` still reports the finding, or the timing does not hold, stop and ask on a thread on S-0060: the story then needs a fix this plan does not have.

## Done when

- The story's Notes say what `flai check` printed with and without the grant, and which run recorded I-0029 against which base.
- `flai check` in the story's worktree reports no `roles.definition` finding.

## Notes
