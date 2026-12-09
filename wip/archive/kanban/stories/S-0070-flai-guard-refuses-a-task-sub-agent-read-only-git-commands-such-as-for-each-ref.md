---
id: S-0070
type: story
nature: improvement
title: flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore
status: done
owner: alex
created: 2026-12-09T00:36:52Z
updated: 2026-12-09T15:20:38Z
transitions:
  - to: ready
    at: 2026-12-09T09:28:33Z
    by: alex
  - to: in-progress
    at: 2026-12-09T09:28:37Z
    by: agent-S-0070
  - to: review
    at: 2026-12-09T09:29:59Z
    by: agent-S-0070
  - to: done
    at: 2026-12-09T15:20:38Z
    by: alex
tags: []
topics: [flai, issues, guard]
touches: [design/conventions/delegation.md, design/issues/I-0042-flai-guard-refuses-a-task-sub-agent-read-only-git-commands-such-as-for-each-ref.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 87
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 1
      hand_edits: 4
      work: 26
  models:
    - model: claude-sonnet-5-5
      input: 66
      output: 9186
      cache_read: 3318118
      cache_write: 107276
      cost: 0.8529
  strategic:
    - kind: planner
      seconds: 40
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 100
          output: 4887
          cache_read: 7916596
          cache_write: 79241
          cost: 1.4907
    - kind: orchestrator
      seconds: 33
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 13
          output: 102
          cache_read: 332617
          cache_write: 82974
          cost: 0.2715
cost_of_delay:
  inputs:
    time_lost_per_cycle: 2m
    by: orchestrator
    at: 2026-12-09T00:42:53Z
  value: 5
  by: planner-S-0070
  at: 2026-12-09T00:43:07Z
forecast:
  duration: 4m
  delivery: 2026-12-09T10:07:00Z
  basis: "Its own forecast of 4m; 2nd in the pull order with an in-progress limit of 4, behind S-0073 and S-0068."
  by: flai
  at: 2026-12-09T09:27:51Z
finalized:
  by: alex
  at: 2026-12-09T09:28:05Z
---
# S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore

## Goal

This story remediates [I-0042](../../../design/issues/I-0042-flai-guard-refuses-a-task-sub-agent-read-only-git-commands-such-as-for-each-ref.md), "flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0042 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0042 is closed with `flai issue close I-0042 --reason` saying what fixed it

## Tasks
- T-0246 Reproduce I-0042 on the installed flai and find which read-only git forms the guard passes
- T-0248 Add the project rule: a sub-agent reads refs and ignored paths with the git forms the guard passes
- T-0251 Close I-0042, naming the rule and what stays flai's

## Notes

### Planning

Written by `planner-S-0070`.

What I found:

- The defect is in flai, whose code is in the system-flow repository. The git commands `flai guard` lets a sub-agent read with are a fixed list, `gitReads` in `flai/internal/guard/guard_tables.go`. Neither `for-each-ref` nor `check-ignore` is in it.
- That holds in the help of the installed flai 1.115.26 (commit 0ac1719c8) and in system-flow's source at a1cd87f79. I found no issue or story for it there. I read both and ran no refused command.
- Other forms pass and should give the same answers: `git branch --list` and `git tag --list` for refs, `git ls-files --others --ignored --exclude-standard` and `git status --ignored` for ignored paths. T-0246 checks this.

Proposed solution, since I-0042 recommends none, put to the operator on TH-0090:

- In signet, as D-0063 does for a flai defect: a project rule in `design/conventions/delegation.md`, then close I-0042 naming what stays flai's. Criterion 1 then holds only while sub-agents follow the rule.
- In system-flow, for the operator to record: add the two commands to the guard's git reads.

No repository test is planned. The behaviour is flai's, and T-0246's probe is the reproduction (D-0045).

Touches:

| Touch | From |
|-------|------|
| `design/conventions/delegation.md` | design: it holds the rules for what a sub-agent may run |
| `design/issues/I-0042-flai-guard-refuses-a-task-sub-agent-read-only-git-commands-such-as-for-each-ref.md` | design: the goal and criterion 2 name it |
| `design/issues/summary.md` | layout: `flai issue close` regenerates it |

None was declared before. `flai touches suggest` listed co-changes of the issue and of `delegation.md` from three template-wide commits. None is taken. No folder touch is kept.

Figures:

- Forecast 4m, not `flai forecast`'s 3m. Its size counts criteria and touches, not the probe. S-0061, a probe, a rule, and a close, took 260 s.
- Delivery 01:11 on 2026-12-09: flai's 01:10 at the time plus that 1m. It does not count a wait for the operator to finalize the draft.
- Cost of delay 5.00 USD a week: `flai cod` on the 2m input at 150 USD an hour. The orchestrator set the input on 2026-12-09, as TH-0090 recommended. Not adjusted: one occurrence gives no better rate.

No `after`: the story reads no other story's output.

### Limit of criterion 1

Criterion 1 holds only while sub-agents follow the rule in `design/conventions/delegation.md`, as D-0063 and TH-0090 set out. The installed flai 1.115.32 (commit 1d374f768) still refuses a sub-agent `git for-each-ref` and `git check-ignore` with exit 2, which T-0246 reproduced with `flai guard` and a `PreToolUse` input carrying an `agent_id`. The rule names the forms the guard passes and keeps a sub-agent from needing the two commands. No repository test covers it, since the behaviour is flai's (D-0045).

The change that stays flai's is to count the two commands among the git commands `flai guard` lets a sub-agent read with, `gitReads` in `flai/internal/guard/guard_tables.go` of the system-flow repository. This story edits no other repository, so recording it there is the operator's.
