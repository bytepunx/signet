---
id: S-0082
type: story
nature: remediation
title: Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase
status: done
owner: alex
created: 2026-12-09T18:06:23Z
updated: 2026-12-09T19:03:12Z
transitions:
  - to: ready
    at: 2026-12-09T18:35:40Z
    by: alex
  - to: in-progress
    at: 2026-12-09T18:35:48Z
    by: agent-S-0082
  - to: review
    at: 2026-12-09T18:46:39Z
    by: agent-S-0082
  - to: done
    at: 2026-12-09T19:03:12Z
    by: alex
tags: []
touches: [scripts/test-story-file-merge.sh, scripts/check-story-tail.sh, system-flow.yaml, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", docs/contributors/index.md, design/conventions/work-management.md, design/issues/I-0060-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 658
  priced_by: harness
  empty_wakes: 6
  turns:
    - day: 2026-12-09
      ceremony: 1
      empty_wakes: 6
      hand_edits: 2
      work: 40
  models:
    - model: claude-sonnet-5-5
      input: 100
      output: 21687
      cache_read: 5906282
      cache_write: 131247
      cost: 1.3327
  strategic:
    - kind: planner
      seconds: 13
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 8
          output: 3223
          cache_read: 334657
          cache_write: 15919
          cost: 0.1294
    - kind: orchestrator
      seconds: 35
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 22
          output: 241
          cache_read: 718718
          cache_write: 92041
          cost: 0.5359
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: orchestrator
    at: 2026-12-09T18:27:35Z
forecast:
  duration: 22m
  delivery: 2026-12-09T19:15:00Z
  basis: "flai forecast: median 106 s per unit of size over 12 done remediation stories, size 12 (2 criteria, 10 touches); kept, since S-0064, the nearest story (a script test, a tier, CI, docs), took 392 s against its 12m forecast."
  by: planner-S-0082
  at: 2026-12-09T18:26:54Z
finalized:
  by: alex
  at: 2026-12-09T18:35:36Z
---
# S-0082 Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase

## Goal

This story remediates [I-0060](../../../design/issues/I-0060-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md), "Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0060 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0060 is closed with `flai issue close I-0060 --reason` saying what fixed it

## Tasks
- T-0299 Reproduce I-0060 in a script test: a branch's append at the end of its story file conflicts with a send-back line, a section above Planning does not
- T-0301 Refuse a story branch that changes the end of its own story file, with scripts/check-story-tail.sh
- T-0303 Run the guard and its test as tiers, in the suite and in CI, and document both scripts
- T-0305 Point the rule at the guard and close I-0060 saying what stays flai's

## Notes

### Limit of criterion 1

Criterion 1 is ticked with its limit: this project cannot stop flai writing the send-back line at the end of Notes. What it adds is a guard, `scripts/check-story-tail.sh` in the `story-file-tail` tier of the close-out, that stops a branch from also changing the end of its story file, and `scripts/test-story-file-merge.sh`, which reproduces the conflict. flai's own write and its commit after the acceptance's stay with system-flow's S-0922. The rule in `design/conventions/work-management.md` stays until S-0922 ships.

### Planning

The proposal, from the issue's four instances (S-0079, seven send-backs): the conflict needs two writes at the end of one file, flai's `moved to in-progress` line in the main checkout and the agent's own Notes text on its branch. flai's write is system-flow's to change, and system-flow's S-0922 is ready for it. S-0079 already added the rule that the agent writes above `### Planning`, but only as prose, which an agent can miss. This story adds what this project can: a script test that reproduces the conflict and the clean case, and a guard in the story's close-out that stops a branch whose diff reaches the last line of its own story file, so the agent hears of it before review rather than at the next acceptance. It does not make flai stop writing the line: the issue is closed saying so, and the rule stays until S-0922 ships and the project upgrades flai.

Tasks, in layers: T-0299 (the reproduction), T-0301 (the guard, after T-0299), T-0303 (tiers, suite, CI, docs, after T-0301), T-0305 (the rule and the issue's closure, after T-0303). Each layer holds one task: T-0299 and T-0301 write `scripts/test-story-file-merge.sh`, T-0303 needs the guard to exist before a tier names it, and T-0305 names the tier in its closing reason.

Touches, where each came from:

- `scripts/test-story-file-merge.sh`, `scripts/check-story-tail.sh`: design, the two scripts the plan adds, named after `scripts/test-convention-merge.sh`.
- `system-flow.yaml`, `scripts/test.sh`, `scripts/README.md`, `.github/workflows/system-flow-check.yml`, `docs/contributors/index.md`: layout and co-change, what S-0064 changed to add `scripts/test-convention-merge.sh` as a tier, to the suite, to CI, and to the docs; `flai touches suggest` listed the README, the workflow, and the contributors guide from the paths `scripts/close-out.sh`, `system-flow.yaml`, and `scripts/test.sh`.
- `design/conventions/work-management.md`: design, the rule S-0079 wrote there for I-0060.
- `design/issues/I-0060-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md`, `design/issues/summary.md`: design, `flai issue close` writes both.
- No folder touch. `scripts/close-out.sh` is not touched: it says to add a project check as a tier in `system-flow.yaml`, not as a step.

Figures:

- Forecast 22m, flai's own: median 106 s a unit of size over 12 done remediation stories, size 12. S-0064, the nearest story, took 392 s, so it may run under.
- Cost of delay: no value yet. The operator's input is missing, so the story's thread asks for it, with a recommendation.
