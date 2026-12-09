---
id: I-0056
title: wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade
class: efficiency
status: closed
count: 1
first_reported: 2026-12-09T01:27:52Z
last_reported: 2026-12-09T01:27:52Z
updated: 2026-12-09T09:30:51Z
---

# I-0056 wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade

## Description
wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade

## Instances

### 2026-12-09T01:27:52Z
Story: S-0074.
2026-12-09: S-0074's `verify` and `kluster_deploy` both answered held (flai serve upgrading to flai 1.115.28). The next wait_for_events answered end: true, because MS-0036 and MS-0040 (task_done's own change notices) awaited other stories and no task was in progress. The agent ended with both jobs pending. A settled reply from the other agent does not start it again, so the story may sit in progress until someone restarts the agent.

## Remediation

Story S-0079 remediates this issue, created from it at 2026-12-09T04:40:01Z.
Closed 2026-12-09T09:30:51Z: Answered with a project rule in design/conventions/work-management.md (settle what awaits another story before holding for a held job; write the narrative state naming each pending job when ended). Read from the record at flai 1.115.32; the held answers were seen at 1.115.28. Stays flai's, for the operator to record in system-flow: wait_for_events counting a pending close-out or deploy job as a reason to wait, and a settled reply starting an ended agent again.
