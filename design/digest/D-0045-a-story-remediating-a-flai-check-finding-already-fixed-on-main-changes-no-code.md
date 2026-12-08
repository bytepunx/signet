---
id: D-0045
title: "A story remediating a `flai check` finding already fixed on main changes no code and adds no repository test: it reproduces the finding once in a scratch copy and closes the issue"
kind: decision
sources: [S-0024, I-0008, S-0026, I-0001, S-0030, I-0010, S-0022, I-0004, S-0051, I-0013, S-0060, I-0029]
topics: [ci, testing, roles]
paths: [design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md, design/workflows/roles, design/issues/I-0001-item-new-refuses-an-epic-given-touches-with-unrelated-doc-topic-findings.md, design/issues/I-0010-flai-check-finds-item-blocked-closed-outside-the-story-at-close-out.md, design/issues/I-0004-flai-verify-panics-with-a-nil-pointer-dereference-at-verify-go-244-when-its-test-tier-is-interrupted.md, docs/operators/smoke-tests.md]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0051, S-0058, S-0060, S-0061, S-0062, T-0175, T-0198, T-0210, T-0211, T-0227, TH-0072, TH-0075, TH-0087]
---

# D-0045 A story remediating a `flai check` finding already fixed on main changes no code and adds no repository test: it reproduces the finding once in a scratch copy and closes the issue

S-0024 remediated I-0008, `roles.baseline` found outside the story at close-out. The four built-in role files had been missing from `design/workflows/roles/`, and commit 8e371d0, a flai template update, had since added them.

> No code change and no repository test: `roles.baseline` is flai's own check over files the template provides, so a test here would test flai. The finding is reproduced once in a scratch copy instead.

Removing the role files in a scratch copy brought the finding back. The agent closed I-0008 naming 8e371d0, and the operator accepted the story.

S-0026 did the same for a defect in the flai binary itself (I-0001, `item_new` refusing an epic), which a later flai release had fixed:

> Criterion 1 ticked with no test: the defect was in flai, and no test tier in this repository covers flai.

It reproduced the calls in a scratch clone, not on the real board, so no throwaway epic reached the board others watch. To show the reproduction still failed on the old release, it installed that release into the worktree's git-ignored `bin/S-0026/` with `flai self-upgrade --dir`, and left the installed flai alone. It closed I-0001, and the operator accepted the story.

S-0022 did the same for a panic in `flai verify` (I-0004), whose code is in the system-flow repository. Where upstream has a test for the fix, that test is the proof:

> Verified criterion 1 by running the upstream test on `git archive` copies of system-flow under the worktree's git-ignored bin/S-0022/, with `go test` directly, because `flai test` runs only signet's tiers. The copies are removed.

The test failed before the fix and passed at the commit the host's flai was built from. The agent closed I-0004 naming the upstream commit, the first release with the fix, and the test. The operator accepted the story.

S-0030 found the cause of I-0010 gone and the issue already closed by S-0032, so its branch changed nothing and it did not close the issue again:

> No test written: the cause was one stale data file, not a defect in this repository's code.

It also noted that flai 1.115.15 leaves an `item.blocked-closed` outside the story out of a story-scoped check, so that finding no longer reaches another story's close-out. The story was accepted.

S-0051 applied it to a failure that was not a `flai check` finding: `smoke-images.yml` could not push the echo images (I-0013), because of a package setting on ghcr.io that was already fixed:

> No code, workflow, or test change, per D-0045: the cause was a package setting on ghcr.io, already fixed, and no repository tier can test it.

The CI record was the proof, in place of a reproduction:

> Criterion 1 verified from the Actions record, with no test: run 42190668838 attempt 1 failed all five pushes, and each image's newest push from `main` succeeded (D-0045). The package settings themselves were not inspected.

It wrote what push access a package needs into [the smoke tests guide](../../docs/operators/smoke-tests.md), closed I-0013, and the operator accepted the story.

S-0060 did the same for I-0029, a `roles.definition` finding that S-0025 had already fixed (D-0043). The finding was gone from every open story branch and came back only with the grant removed. The story changed no code, closed I-0029, and the operator accepted it.

Sources: S-0024 narrative, Decisions (`wip/archive/agents/S-0024.md`); I-0008; S-0026 narrative, Decisions (`wip/archive/agents/S-0026.md`); I-0001; S-0030 narrative, Decisions (`wip/archive/agents/S-0030.md`); I-0010; S-0022 narrative, Decisions (`wip/archive/agents/S-0022.md`); I-0004; S-0051 narrative, Decisions (`wip/archive/agents/S-0051.md`); I-0013; S-0060 narrative, Log and Decisions (`wip/archive/agents/S-0060.md`); I-0029.
