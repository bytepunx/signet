---
id: D-0070
title: "Commit nothing on a story's branch after its move to review: the review's state job waits for a deploy at the old head and stream sync is refused"
kind: cause
sources: [I-0055, S-0069, S-0083, TH-0114, TH-0119]
topics: [kluster, deployment, git, flai, issues]
paths: [design/conventions/work-management.md, design/issues/I-0055-a-commit-on-a-story-s-branch-after-its-move-to-review-leaves-the-review-s-state.md]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: [S-0083]
---

# D-0070 Commit nothing on a story's branch after its move to review: the review's state job waits for a deploy at the old head and stream sync is refused

**The title's advice is out of date.** flai 1.115.46 fixed the cause (system-flow S-0923): a review's state job now reads the branch's head while it waits, ends as `head moved` when the branch has moved off it, sends nothing back, and a job starts at the new head. signet added no rule or runbook for it.

Before the fix, S-0069 moved to review, then committed a new issue. flai serve deployed and checked the new head, but the review's state job still waited for a record at the old one, and `flai stream sync` was refused while it ran. The job ended only when the agent moved the story back to in-progress. S-0079 hit the same fault when a rewrite of its branch moved the head, and alex sent it back to end the job (TH-0114).

S-0083 was planned as a project rule here (TH-0119). Its agent found the fix already released, and closed I-0055 with no signet change (D-0045). The operator accepted it.

Sources: I-0055, S-0069 (`wip/archive/agents/S-0069.md`, Decisions), S-0083 (`wip/archive/agents/S-0083.md`, Decisions), TH-0114, TH-0119.
