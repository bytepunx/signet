---
id: T-0138
type: task
nature: remediation
title: Close I-0004 with the upstream fix as its reason
status: done
parent: S-0022
owner: alex
created: 2026-12-06T08:32:31Z
updated: 2026-12-06T21:46:27Z
transitions:
  - to: ready
    at: 2026-12-06T21:44:12Z
    by: agent-S-0022
  - to: in-progress
    at: 2026-12-06T21:44:12Z
    by: agent-S-0022
  - to: done
    at: 2026-12-06T21:46:27Z
    by: agent-S-0022
stream: S-0022
tags: []
touches: [design/issues/I-0004-flai-verify-panics-with-a-nil-pointer-dereference-at-verify-go-244-when-its-test-tier-is-interrupted.md, design/issues/summary.md]
usage:
  source: log
  seconds: 135
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 3185
      cache_read: 616736
      cache_write: 18178
      cost: 0.1663
---
# T-0138 Close I-0004 with the upstream fix as its reason

## Work

The panic I-0004 describes is in flai, not in signet: `flai/cmd/verify.go` is in the system-flow repository, and signet holds no copy of it. The fix is there already: commit f2e078a44 ("keep the run's error apart from recordNotes' error in flai verify", system-flow S-0861, I-0430) stops `verifyStory` assigning `recordNotes`' result to the run's error, which made the stopped case call `Error` on nil. Its test is `TestVerifyInterruptedUnderRecordIssuesReportsTheStop` in `flai/cmd/verify_test.go`. The fix is in the flai tags from `flai/v1.115.10`, and the host runs flai 1.115.15.

Close the issue with `flai issue close I-0004 --reason "<reason>"`, the reason naming system-flow S-0861, commit f2e078a44, I-0430, the test above, and flai 1.115.10 as the first release with the fix. Run it from the story's worktree, so the change to the issue file and to `design/issues/summary.md` lands on the story branch. Do not change any file outside `design/issues/`: there is nothing in signet to fix.

## Done when

- [ ] `flai issue close I-0004` has run with a reason naming the upstream fix, its test, and the release that carries it.
- [ ] I-0004's status is closed, and `design/issues/summary.md` no longer lists it as open.
- [ ] `flai check --strict` is clean for the story.

## Notes
