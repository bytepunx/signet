---
id: D-0063
title: A flai defect signet cannot fix is answered with a project rule here, naming what stays flai's, and a criterion that rule meets is ticked with its limit written in the story's Notes
kind: decision
sources: [TH-0035, TH-0077, S-0061, I-0031, S-0059, I-0027]
topics: [flai, issues]
paths: [design/conventions]
date: 2026-12-08
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0063 A flai defect signet cannot fix is answered with a project rule here, naming what stays flai's, and a criterion that rule meets is ticked with its limit written in the story's Notes

TH-0035 asked what to do with a story whose defect is in the flai binary, which this repository does not contain. It was resolved:

> Keep S-0026 and run T-0127 first. If the installed flai still refuses, close I-0001 with the workaround rule (T-0129) as its answer and report the defect upstream.

S-0061 followed it for a defect in how flai closes an issue (I-0031), with the plan the orchestrator approved on TH-0077:

> Ticked criterion 1 with its limit written in the story's Notes: flai still fails on an uncommitted issue, and the rule keeps the state from arising. This follows TH-0077's approved plan and TH-0035.

It closed I-0031 naming the rules and system-flow's own record of the defect, and the operator accepted the story. S-0059 closed I-0027 the same way, saying that the story pack from flai still asks every story to deploy.

When a later flai release has already fixed the defect, D-0045 applies instead.

Sources: TH-0035, TH-0077, S-0061 (`wip/archive/agents/S-0061.md`, Decisions), I-0031, S-0059, I-0027.
