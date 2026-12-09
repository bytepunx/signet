---
id: D-0070
title: "Commit nothing on a story's branch after its move to review: the review's state job waits for a deploy at the old head and stream sync is refused"
kind: cause
sources: [I-0055, S-0069]
topics: [kluster, deployment, git]
paths: [design/conventions/work-management.md]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0070 Commit nothing on a story's branch after its move to review: the review's state job waits for a deploy at the old head and stream sync is refused

S-0069 moved to review, then recorded an issue and committed it, which flai accepted. flai serve deployed and checked the new head, but the review's state job still waited for a record at the old one, and `flai stream sync` was refused while it ran.

The job ended, failed, only when the agent moved the story back to in-progress. The agent then closed out again. Record issues and make every commit before the move to review.

This is flai's behaviour, so the fix belongs to system-flow. I-0055 was open when this was written.

Sources: I-0055, S-0069 (`wip/archive/agents/S-0069.md`, Decisions).
