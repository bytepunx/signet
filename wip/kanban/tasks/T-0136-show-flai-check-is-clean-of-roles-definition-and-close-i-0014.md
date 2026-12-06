---
id: T-0136
type: task
nature: remediation
title: Show flai check is clean of roles.definition and close I-0014
status: backlog
parent: S-0025
owner: alex
created: 2026-12-06T08:31:49Z
updated: 2026-12-06T08:31:49Z
transitions: []
stream: S-0025
tags: [flai, issue]
touches: [design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
after: [T-0134]
---
# T-0136 Show flai check is clean of roles.definition and close I-0014

## Work

Waits for T-0134, which changes the role file this task checks.

1. In the story's worktree, after `flai stream sync`, run `flai check` and `flai check --strict`. Neither may print `roles.definition`, for `design/workflows/roles/orchestrator.md` or for any file under `.claude/agents/`. Also run `flai role definition --write` and check that `.claude/agents/analyzer.md`, `curator.md`, `orchestrator.md`, and `planner.md` still link to `../../.flai-cache/agents/<name>.md` (I-0009's fix, S-0032). Where `flai check` still reports a finding, stop, name the file and its message in the story's Notes, and ask on the plan's thread.
2. Write the result in the story's Notes under `### Planning`: the commands run and that `roles.definition` was absent. This is the test that reproduces the finding: the finding is `flai check` output, and no other test fits.
3. Close the issue with `flai issue close I-0014 --reason "fixed by S-0025: verify is granted to the orchestrator role under accept_reviews in design/workflows/roles/orchestrator.md (<commit>)"`, naming the commit of T-0134. Do not close I-0009, which S-0032 closed.

## Done when

- `flai check` and `flai check --strict` print no `roles.definition` finding on the story's branch.
- The Notes record the commands and the result.
- I-0014 is closed with a reason that names the fix and its commit.
- The markdown lint passes.

## Notes
