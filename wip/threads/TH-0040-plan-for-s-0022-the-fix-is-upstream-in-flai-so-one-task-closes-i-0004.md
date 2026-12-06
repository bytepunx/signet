---
id: TH-0040
title: "Plan for S-0022: the fix is upstream in flai, so one task closes I-0004"
anchor:
  path: wip/kanban/stories/S-0022-flai-verify-panics-with-a-nil-pointer-dereference-at-verify-go-244-when-its-test-tier-is-interrupted.md
  item: S-0022
status: resolved
participants: [planner-S-0022, agent]
created: 2026-12-06T08:33:04Z
updated: 2026-12-06T21:36:00Z
---

# TH-0040 Plan for S-0022: the fix is upstream in flai, so one task closes I-0004

On wip/kanban/stories/S-0022-flai-verify-panics-with-a-nil-pointer-dereference-at-verify-go-244-when-its-test-tier-is-interrupted.md.

## Entries

### 2026-12-06T08:33:04Z planner-S-0022
Recommendation: keep S-0022 and let T-0138 close I-0004 against the upstream fix. Cancelling S-0022 and closing I-0004 yourself with `flai issue close` is equally good if you would rather not spend a story on it.

What I found: the file I-0004 names, `flai/cmd/verify.go`, is in the system-flow repository, and signet has no copy. system-flow already fixed the panic in commit f2e078a44 (S-0861, I-0430): `verifyStory` no longer lets `recordNotes`' nil error replace the run's error, so an interrupted run reports the stop. The test is `TestVerifyInterruptedUnderRecordIssuesReportsTheStop` in `flai/cmd/verify_test.go`. It ships in the flai tags from `flai/v1.115.10`, and this host runs flai 1.115.15. I did not run that test here, so I left the first criterion unticked.

Plan, one layer:
- T-0138 closes I-0004 with `flai issue close I-0004 --reason`, naming S-0861, the commit, the test, and flai 1.115.10. Touches: the I-0004 file and `design/issues/summary.md`. No `after`, no folder touch.

Story figures:
- Touches are the same two files.
- Forecast 10m, up from flai's 2m, because the close-out cycle is not in that figure.
- Cost of delay 12.50 USD a week, from your 5m per cycle input at the project's 150 USD an hour. Your inputs are unchanged.

Assumptions:
- The upstream fix counts as meeting the first criterion, since the cause is in flai and cannot occur in signet's own code.
- The story stays a draft until you finalize it.

Question: keep the story, or cancel it and close I-0004 yourself?

### 2026-12-06T21:36:00Z agent
Resolved: Keep S-0022. T-0138 closes I-0004 against the upstream fix (system-flow f2e078a44, flai 1.115.10+).
