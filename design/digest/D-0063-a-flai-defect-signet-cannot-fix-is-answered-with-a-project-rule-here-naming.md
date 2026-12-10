---
id: D-0063
title: A flai defect signet cannot fix is answered with a project rule here, naming what stays flai's, and a criterion that rule meets is ticked with its limit written in the story's Notes
kind: decision
sources: [TH-0035, TH-0077, S-0061, I-0031, S-0059, I-0027, S-0052, I-0016, TH-0076, S-0062, I-0034, S-0058, I-0026, TH-0075, S-0065, I-0049, TH-0087, S-0070, I-0042, S-0079, I-0056, S-0081, I-0059, TH-0115]
topics: [flai, issues]
paths: [design/conventions, docs/operators/kluster.md, design/conventions/delegation.md, design/conventions/work-management.md, scripts/kluster-ready.sh]
date: 2026-12-08
status: active
absorbed_by: ""
asked_again: [TH-0087]
cited: [S-0052, S-0053, S-0058, S-0065, S-0068, S-0070, S-0079, S-0081, S-0083, T-0229, T-0251, T-0262, T-0286, TH-0075, TH-0076, TH-0085, TH-0087, TH-0090, TH-0092, TH-0099, TH-0119]
---

# D-0063 A flai defect signet cannot fix is answered with a project rule here, naming what stays flai's, and a criterion that rule meets is ticked with its limit written in the story's Notes

TH-0035 asked what to do with a story whose defect is in the flai binary, which this repository does not contain. It was resolved:

> Keep S-0026 and run T-0127 first. If the installed flai still refuses, close I-0001 with the workaround rule (T-0129) as its answer and report the defect upstream.

S-0061 followed it for a defect in how flai closes an issue (I-0031), with the plan the orchestrator approved on TH-0077:

> Ticked criterion 1 with its limit written in the story's Notes: flai still fails on an uncommitted issue, and the rule keeps the state from arising. This follows TH-0077's approved plan and TH-0035.

It closed I-0031 naming the rules and system-flow's own record of the defect, and the operator accepted the story. S-0059 closed I-0027 the same way, saying that the story pack from flai still asks every story to deploy.

S-0052 did the same for flai reading the `kluster:` block from `main` (I-0016): a project rule, an operator page, and criterion 1 ticked with its limit. The operator accepted it. The story edits no other repository, so recording the flai change in system-flow was left to the operator (TH-0076).

S-0062 did the same for `flai accept` and `flai release` making a criterion that needs a publish impossible to tick (I-0034). It wrote a project rule, with no test and no ADR because no tool enforces it. Its Notes say that warning of such a criterion, or holding `after` until a publish, would be a system-flow change. The operator accepted it.

S-0058 did the same for flai writing `touches` on an epic that `flai edit` then refuses to change or clear (I-0026). The planner and the orchestrator had first recommended keeping the story a draft until a flai release fixed the defect (TH-0075). alex finalized it with that thread open, so its agent did not block to wait for the release. It wrote the rule, and alex accepted the story.

S-0065 did the same for flai answering a kluster teardown with the story's running deploy job and queuing nothing (I-0049). Its planner asked which solution to take (TH-0087), and the orchestrator approved the rule, citing this entry. The agent showed the defect against a running deploy job, wrote the rule, and added no repository test because the behaviour is flai's. alex accepted the story.

S-0070 did the same for `flai guard` refusing a task sub-agent the read-only `git for-each-ref` and `git check-ignore` (I-0042). It reproduced the refusal on flai 1.115.32, wrote the rule in `design/conventions/delegation.md` naming the forms the guard passes, and ticked criterion 1 with its limit in the story's Notes: the rule only keeps a sub-agent from needing the commands, and the guard change stays system-flow's. The operator accepted it.

S-0079 did the same for `wait_for_events` ending a story's agent while its close-out and kluster deploy were held for a flai serve upgrade (I-0056). It wrote a project rule in `design/conventions/work-management.md`: settle what awaits another story before holding for a held job, and write the narrative's state naming each pending job when ended. It closed I-0056 naming what stays flai's, which is `wait_for_events` counting a pending close-out or deploy job as a reason to wait, and a settled reply starting an ended agent again. The plan was kept as the planner drafted it (TH-0099). The operator accepted the story.

S-0081 did the same for flai serve's review deploy failing at its `up` step when the Docker daemon is stopped, for a story that needs no deploy (I-0059). It wrote `scripts/kluster-ready.sh` with its test, a rule in `design/conventions/work-management.md`, and a runbook section in `docs/operators/kluster.md`: a story's agent runs the script before review and asks on a thread when the daemon or cluster does not answer. alex finalized the story with the reword of criterion 1 on TH-0115 unanswered, so its agent ticked criterion 1 with its limit written in Notes: the cause is flai's `up` step, which runs `kluster status` before any script here. It closed I-0059 naming what stays flai's: skipping the review deploy of a story that needs none, and telling a stopped daemon from a failed deploy. The plan was kept as the planner drafted it. The operator accepted the story.

When a later flai release has already fixed the defect, D-0045 applies instead.

Sources: TH-0035, TH-0077, S-0061 (`wip/archive/agents/S-0061.md`, Decisions), I-0031, S-0059, I-0027, S-0052 (`wip/archive/agents/S-0052.md`, Decisions), I-0016, TH-0076, S-0062 (`wip/archive/agents/S-0062.md`, Decisions), I-0034, S-0058 (`wip/archive/agents/S-0058.md`, Decisions), I-0026, TH-0075, S-0065 (`wip/archive/agents/S-0065.md`, Decisions), I-0049, TH-0087, S-0070 (`wip/archive/agents/S-0070.md`, Decisions), I-0042, S-0079 (`wip/archive/agents/S-0079.md`, Decisions), I-0056, S-0081 (`wip/archive/agents/S-0081.md`, Decisions), I-0059.
