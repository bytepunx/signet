---
id: I-0060
title: Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase
class: defect
status: closed
count: 4
first_reported: 2026-12-09T16:37:23Z
last_reported: 2026-12-09T17:23:44Z
updated: 2026-12-09T18:38:56Z
---

# I-0060 Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase

## Description
Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase

## Instances

### 2026-12-09T16:37:23Z
Story: S-0079.
2026-12-09: S-0079 was sent back from review four times on TH-0107, TH-0108, TH-0109 and TH-0110, each because the rebase onto main stopped on the story file. flai appends a 'moved to in-progress' line at the end of the story's Notes at each send-back, and the agent's own section (Limit of criterion 1) sits at the same end, so the replay of the commit that added it conflicts every time main gains another such line. The agent keeps both sides and closes out again; each round costs a close-out and a move to review. The conflict is on a line only flai writes.

### 2026-12-09T17:05:44Z
Story: S-0079.
2026-12-09: a fifth send-back (TH-0111): the same story-file conflict at the next acceptance, after the I-0060 commit. Settled by keeping both sides again.

### 2026-12-09T17:19:39Z
Story: S-0079.
2026-12-09: a sixth send-back (TH-0112). The line reaches main through 'chore: [S-0079] commit the main checkout's wip and design before accepting', which commits the main checkout's story file with the new line at each acceptance. The branch's own Notes section sits at the same tail, so every acceptance conflicts again until the story's own commits no longer append there; the agent can only resolve and close out again.

### 2026-12-09T17:23:44Z
Story: S-0079.
2026-12-09: a seventh send-back (TH-0113), same cause. Each round costs a rebase, a close-out and a move to review.

## Remediation

Story S-0082 remediates this issue, created from it at 2026-12-09T18:06:23Z.
Closed 2026-12-09T18:38:56Z: A branch's own text at the end of its story file is now stopped at the close-out: the story-file-tail tier runs scripts/check-story-tail.sh, which refuses a branch whose change to its story file reaches the file's last line, and scripts/test-story-file-merge.sh reproduces the conflict in a rebase and in a trial merge and pins that a section under ## Notes above ### Planning merges clean. What stays with flai is its own send-back line at the end of Notes and its commit after the acceptance's: system-flow S-0922. The rule in design/conventions/work-management.md stays until S-0922 ships and the project upgrades flai.
