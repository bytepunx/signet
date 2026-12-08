---
id: T-0205
type: task
nature: remediation
title: Reproduce I-0023 with real cargo from two checkouts, then close the issue
status: backlog
parent: S-0056
owner: alex
created: 2026-12-07T23:55:05Z
updated: 2026-12-07T23:55:05Z
transitions: []
stream: S-0056
tags: [testing, docker]
touches: [design/issues/I-0023-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md, design/issues/summary.md]
after: [T-0201]
---
# T-0205 Reproduce I-0023 with real cargo from two checkouts, then close the issue

## Work

It waits for T-0201, whose script it runs and whose fix the issue's closing reason names.

Repeat the instance from S-0038 with real Docker, using the story's worktree and a throwaway second checkout in a scratch directory:

1. Add a throwaway test to the sources of one checkout.
2. Build the other checkout, without that test, after those sources were written.
3. Run the first checkout filtered to the new test. It must run that one test, not find none.

Remove the throwaway test and the scratch checkout, and commit neither. Write what the run printed in this task's `## Notes`. Then tick the first criterion and close the issue with `flai issue close I-0023 --reason`, saying what fixed it, and tick the second.

## Done when

- The filtered run found the new test, and this task's Notes say so.
- I-0023 is closed with its reason, and `design/issues/summary.md` agrees.
- Neither checkout holds the throwaway test.

## Notes
