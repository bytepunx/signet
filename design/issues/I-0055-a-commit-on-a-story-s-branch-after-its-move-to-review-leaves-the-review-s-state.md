---
id: I-0055
title: A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused
class: defect
status: closed
count: 1
cost: 10m
first_reported: 2026-12-09T01:27:15Z
last_reported: 2026-12-09T01:27:15Z
updated: 2026-12-10T20:45:02Z
---

# I-0055 A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused

## Description
A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused

## Instances

### 2026-12-09T01:27:15Z
Story: S-0069.
S-0069 moved to review at head caec3e5 at 01:19:38Z. Its agent then recorded I-0053 with `issue_new` and `commit`, which flai accepted, moving the head to 83b101d. flai serve's kluster pass deployed and checked 83b101d, and both passed by about 01:23Z. The review's state job S-0069-20261209T011938Z still waited for a record at caec3e5, as its log says, and `flai stream sync` was refused while the job ran. The job ended, failed, at 01:27:11Z, only when the agent moved the story back to in-progress. The review also deployed a namespace for a change that touches nothing the deploy reads. This is flai's behaviour, so the fix belongs to system-flow: a state job should take the deploy at a later head, or end when the head moves.

## Remediation

Story S-0083 remediates this issue, created from it at 2026-12-10T20:36:42Z.
Closed 2026-12-10T20:45:02Z: Fixed in flai 1.115.46 (system-flow S-0923, commit 161d87cf5): a review's state job now reads the branch's head while it waits, ends as 'head moved' when the branch has moved off it, sends nothing back, and a job starts at the new head. The installed flai 1.115.54 has the fix. flai's test TestAStateJobWhoseBranchMovesEndsAndOneStartsAtTheNewHead passes on that source and times out with the check removed. The same fault hit S-0079 on 2026-12-09, where the head moved by a rewrite of the branch and alex sent the story back to end the job (TH-0114). No signet change was needed.
