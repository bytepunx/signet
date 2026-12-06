---
id: S-0024
type: story
nature: improvement
title: "flai check finds `roles.baseline` outside the story at close-out"
status: done
owner: alex
created: 2026-11-05T19:24:45Z
updated: 2026-12-06T23:19:48Z
transitions:
  - to: ready
    at: 2026-12-06T21:39:20Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-06T22:38:18Z
    by: agent-S-0024
  - to: review
    at: 2026-12-06T22:59:12Z
    by: agent-S-0024
  - to: done
    at: 2026-12-06T23:19:48Z
    by: alex
tags: [flai, issue]
topics: [roles, planning]
touches: [design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md, design/issues/summary.md, wip/kanban/stories/S-0024-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md, design/issues/I-0027-a-story-with-nothing-to-deploy-takes-one-of-the-two-kluster-agent-namespaces-so.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1259
  priced_by: harness
  turns:
    - day: 2026-12-06
      hand_edits: 3
      work: 92
  models:
    - model: claude-sonnet-5-5
      input: 198
      output: 22069
      cache_read: 12907429
      cache_write: 150586
      cost: 2.1142
  strategic:
    - kind: planner
      seconds: 11
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 15
          output: 1892
          cache_read: 518511
          cache_write: 14300
          cost: 0.2015
    - kind: orchestrator
      seconds: 31
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 16
          output: 143
          cache_read: 353453
          cache_write: 79043
          cost: 0.2904
cost_of_delay:
  value: 2.5
  by: alex
  at: 2026-12-06T21:37:22Z
forecast:
  duration: 30m
  delivery: 2026-12-07T00:24:00Z
  basis: "Its own forecast of 30m; 1st in the pull order with an in-progress limit of 4, behind S-0022, S-0023, S-0038 and S-0039."
  by: flai
  at: 2026-12-06T22:20:31Z
finalized:
  by: alex
  at: 2026-12-06T21:37:23Z
---
# S-0024 flai check finds `roles.baseline` outside the story at close-out

## Goal

This story remediates [I-0008](../../../design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md), "flai check finds `roles.baseline` outside the story at close-out". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0008 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0008 is closed with `flai issue close I-0008 --reason` saying what fixed it

## Tasks
- T-0124 Confirm flai check reports no roles.baseline finding on the story branch
- T-0126 Close I-0008 with the commit that fixed it

## Notes

### Planning

Finding: the cause is already gone, so the story is a verification and a closing, not a build. I-0008's three instances (S-0010, S-0009, S-0031; the last at 2026-11-06T07:23:54Z) all list the same four missing files, `design/workflows/roles/{analyzer,curator,orchestrator,planner}.md`. Commit 8e371d0 ("chore: update flai template to latest", 2026-11-06T07:31:17Z) added them, eight minutes after the last instance. On main today `flai check` prints no `roles.baseline` finding. Its one role finding is `roles.definition` on `orchestrator.md`, which is I-0014 and S-0025's.

Proposed solution (the issue asks for one): no code change. Keeping the template's role files in the repository is what flai's own `roles.baseline` advises; a repository test of it would test flai, not this project. Criterion 1 is met by T-0124's evidence (the commit, `flai check` clean of the finding, and each open branch holding the files) instead of a test.

Touches, each with its source:

- `design/issues/I-0008-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md`, `design/issues/summary.md`: layout, the files `flai issue close` rewrites (T-0126). The story declared no touches.
- `wip/kanban/stories/S-0024-flai-check-finds-roles-baseline-outside-the-story-at-close-out.md`: layout, where T-0124 writes its evidence. `flai touches suggest` ran no suggestion: the story declared no touches and no path was given.
- No folder touch is kept. No design document is linked besides the issue.

`after`: none. No story's output is read.

Forecast: 30m, adjusted up from flai's 2m (median 32 s per size unit over 5 improvement stories, size 2, 0 touches). The median measures stories that change files; these tasks run git and flai commands across open branches and a close-out.

Cost of delay: not set. The story has no inputs from the operator and no epic to take a share of; `flai cod S-0024` refuses. The question is on the plan's thread.

Task order: T-0124 (layer 1), then T-0126 (layer 2, after T-0124, since the closing reason cites its evidence). T-0125 is not this story's.

### Evidence (T-0124)

Observed 2026-12-06 with flai 1.115.15 on `story/S-0024` at 790df06.

- Fix: 8e371d0 added `analyzer.md`, `curator.md`, `orchestrator.md`, and `planner.md` under `design/workflows/roles/`. All four are tracked.
- Check: `flai check` and `flai check --strict` print no `roles.baseline`. The one `roles.definition` error on `orchestrator.md` is I-0014 and S-0025's, and is left alone.
- Reproduction: in a scratch copy of the branch with the four files removed, `flai check` printed one `roles.baseline` warning per file, as in I-0008's instances. With the files restored it printed none. The copy was deleted.
- Branches: `main`, `story/S-0022` (7a30a6f), `story/S-0023` (f730073), `story/S-0024`, `story/S-0025` (790df06), `story/S-0038` (bb6ddb0), and `story/S-0039` (acfcbbf) each hold the four files.
- Test: none added. The check is flai's own, over files the template provides.

### Kluster

The deploy passed at a37cfdd (job S-0024-deploy-20261206T225039Z), and the close-out counts it at the head bcf3a3f. Neither criterion can be verified in a cluster: the branch changes only `design/issues/` markdown.

The deploy held one of two agent namespace slots, and the deploys of S-0038 (22:52:12Z) and S-0026 (22:54:17Z) were refused meanwhile (I-0027). A teardown (job S-0024-teardown-20261206T225345Z) was requested and was still queued when the story moved to review.
