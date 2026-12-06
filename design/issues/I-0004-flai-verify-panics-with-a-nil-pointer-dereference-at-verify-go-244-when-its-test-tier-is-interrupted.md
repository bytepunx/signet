---
id: I-0004
title: "flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted"
class: defect
status: closed
count: 1
cost: 5m
first_reported: 2026-10-28T00:16:42Z
last_reported: 2026-10-28T00:16:42Z
updated: 2026-12-06T21:46:24Z
---

# I-0004 flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted

## Description
flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted

## Instances

### 2026-10-28T00:16:42Z
Story: S-0007.
The close-out was killed during the test tier after 20 minutes; flai verify S-0007 then printed 'stopped at test (interrupted)' followed by a SIGSEGV in verifyStory (flai/cmd/verify.go:244) instead of recording the stop.

## Remediation

Story S-0022 remediates this issue, created from it at 2026-10-28T05:51:49Z.
Closed 2026-12-06T21:46:24Z: Fixed upstream in flai, which holds the code this issue names: system-flow S-0861, commit f2e078a44 (system-flow I-0430), keeps the run's error apart from recordNotes' error in flai verify, so an interrupted run under --record-issues reports the stop instead of panicking. The first release with the fix is flai/v1.115.2; this host runs flai 1.115.15. Its test, TestVerifyInterruptedUnderRecordIssuesReportsTheStop in flai/cmd/verify_test.go, was run for S-0022: it fails with the nil pointer dereference at 0ace978b6, before the fix, and passes at 11a663af0, the commit flai 1.115.15 was built from. Nothing in signet changed.
