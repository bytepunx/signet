---
id: T-0311
type: task
nature: remediation
title: Add the project rule to commit nothing after the move to review, and the runbook that ends a waiting job
status: cancelled
parent: S-0083
owner: alex
created: 2026-12-10T20:39:50Z
updated: 2026-12-10T20:44:49Z
transitions:
  - to: cancelled
    at: 2026-12-10T20:44:49Z
    by: agent-S-0083
stream: S-0083
tags: [flai, review]
touches: [design/conventions/work-management.md, docs/operators/kluster.md]
after: [T-0309]
---
# T-0311 Add the project rule to commit nothing after the move to review, and the runbook that ends a waiting job

## Work

This task waits for T-0309, since the rule and the runbook say only what that task found.

1. In `design/conventions/work-management.md`, below the marker under `## Project additions`, add a rule that cites I-0055:
   - Make every commit before the move to review, an issue's record among them: `issue_new` or `flai issue new` and its commit come before the close-out.
   - After the move, commit nothing on the story's branch.
   - When something must still be committed, move the story back to in-progress first, with a reason, then commit, close out again, and move it to review again.
   - When the head has moved already, and the review's job waits for a deploy at the old head or `flai stream sync` is refused, move the story back to in-progress, which ends the job, then close out and move it to review again.
   - Say what stays flai's: a state job takes the deploy at a later head, or ends when the head moves. Say to remove the rule once flai does either.
2. In `docs/operators/kluster.md`, add a section near `## When the Docker daemon is stopped` for the operator who finds a story in review whose job waits for a deploy at a head the branch no longer has: how it shows, the command that sends the story back with a reason, and what happens next. Bump `updated`.
3. Link the rule and the section to each other. Do not copy one into the other.

Add no script, hook, or change to `.claude/settings.json`.

## Done when

- The rule is under Project additions in `design/conventions/work-management.md`, covering the commit before review, the order when a commit is still needed, and the recovery, and naming what stays flai's.
- `docs/operators/kluster.md` has the section, with the command, and it and the rule link to each other.
- `flai test` passes on both files, and `flai check --strict` is clean.

## Notes
- 2026-12-10T20:44:49Z: moved to cancelled: flai 1.115.46 fixed I-0055 (T-0309): a review's state job now ends when the branch head moves, so no rule or runbook is needed
