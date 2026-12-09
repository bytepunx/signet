---
id: I-0044
title: Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict
class: efficiency
status: closed
count: 2
cost: 3m
first_reported: 2026-12-08T03:16:46Z
last_reported: 2026-12-08T03:53:19Z
updated: 2026-12-09T00:12:35Z
---

# I-0044 Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict

## Description
Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict

## Instances

### 2026-12-08T03:16:46Z
Story: S-0061.
S-0061's two rules, appended under the project additions of design/conventions/work-management.md, conflicted in a trial merge with S-0059 and S-0062, which appended their own there. S-0059 was accepted meanwhile, and the sync stopped on the file. S-0061 moved its rules to continuous-improvement.md.

### 2026-12-08T03:53:19Z
Story: S-0058.
S-0058 appended a rule at the end of work-management.md's project additions, and flai stream sync reported a conflict with S-0062, in review, which had appended there too (MS-0027). Moving the new rule to the top of the section, and amending the commit, made the two merge cleanly.

## Remediation

Story S-0064 remediates this issue, created from it at 2026-12-08T03:46:28Z.
Closed 2026-12-09T00:12:35Z: The convention files merge by union, so two stories' appended project rules no longer conflict (ADR-0005, .gitattributes). scripts/test-convention-merge.sh reproduces the conflict without the attribute and passes with it. Union can drop a first or last line two new rules share, with no conflict: design/conventions/git.md says to read the file after a sync (TH-0086).
