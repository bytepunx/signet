---
id: S-0026
type: story
nature: remediation
title: item_new refuses an epic given touches with unrelated doc.topic findings
status: done
owner: alex
created: 2026-11-05T19:24:46Z
updated: 2026-12-06T23:25:18Z
transitions:
  - to: ready
    at: 2026-12-06T22:16:46Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-06T22:45:01Z
    by: agent-S-0026
  - to: review
    at: 2026-12-06T22:54:24Z
    by: agent-S-0026
  - to: done
    at: 2026-12-06T23:25:18Z
    by: alex
tags: [docs]
touches: [design/issues/I-0001-item-new-refuses-an-epic-given-touches-with-unrelated-doc-topic-findings.md, design/issues/summary.md, design/issues/I-0026-flai-creates-an-epic-with-touches-that-flai-edit-then-refuses-to-change-or-clear.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 570
  priced_by: harness
  turns:
    - day: 2026-12-06
      ceremony: 1
      work: 53
  models:
    - model: claude-sonnet-5-5
      input: 116
      output: 33464
      cache_read: 7626937
      cache_write: 163034
      cost: 1.7497
  strategic:
    - kind: orchestrator
      seconds: 15
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 7
          output: 44
          cache_read: 247891
          cache_write: 31041
          cost: 0.1873
cost_of_delay:
  inputs:
    time_lost_per_cycle: 8m
    by: flai
    at: 2026-11-05T19:24:46Z
  value: 20
  by: planner-S-0026
  at: 2026-12-06T08:31:08Z
forecast:
  duration: 30m
  delivery: 2026-12-06T23:26:00Z
  basis: "Its own forecast of 30m; 1st in the pull order with an in-progress limit of 4, behind S-0022, S-0024, S-0025 and S-0038."
  by: flai
  at: 2026-12-06T22:44:54Z
finalized:
  by: alex
  at: 2026-12-06T21:37:24Z
---
# S-0026 item_new refuses an epic given touches with unrelated doc.topic findings

## Goal

This story remediates [I-0001](../../../design/issues/I-0001-item-new-refuses-an-epic-given-touches-with-unrelated-doc-topic-findings.md), "item_new refuses an epic given touches with unrelated doc.topic findings". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0001 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0001 is closed with `flai issue close I-0001 --reason` saying what fixed it

## Tasks
- T-0127 Reproduce I-0001 against the installed flai and record the result
- T-0129 Record the epic-without-touches rule under the work-management project additions
- T-0131 Close I-0001 with the reason the reproduction and the rule give

## Notes

Cost of delay inputs set by flai from I-0001. time_lost_per_cycle 8m: 10m per occurrence × 1 occurrence ÷ 1.3 cycles of 168h (first reported 2026-10-27T19:48:36Z, 9 days before this story).

### Planning

The defect is in the `flai` binary (installed 1.115.15), which this repository does not contain: `item_new` and its `flai check` run live there, and no file here changes what it refuses. What this repository can do is verify whether the defect still occurs, record the rule agents follow meanwhile, and close the issue with an accurate reason. The first acceptance criterion can be met only if the installed flai already fixed it; otherwise it needs the operator's decision, asked on the plan's thread.

Touches, all files and none a folder:

- `design/conventions/work-management.md`: the project additions section, where the epic-without-touches rule goes (design, layout).
- `design/issues/I-0001-item-new-refuses-an-epic-given-touches-with-unrelated-doc-topic-findings.md` and `design/issues/summary.md`: `flai issue close` writes both (design, layout).
- `flai touches suggest` on those paths listed only issue files that co-changed with them, so it added none.

Forecast 30m, adjusted up from flai's 2m, which comes from four done remediation stories at size 2 with no touches. The cost of delay stands at 20.00 USD a week from the operator's input of 8m per cycle at the 150 USD hourly rate; I did not change it.

No `after` on any story: it reads nothing another story writes.

### Result

- The refusal I-0001 describes no longer occurs on flai 1.115.15. It does on flai 1.71.0, with the same three findings. T-0127's notes hold the cases.
- `touches` was not the trigger: a topic new to the project was. The planned convention rule (T-0129) was therefore not written, and `design/conventions/work-management.md` is unchanged.
- No test was added. The defect was in flai, whose source is not in this repository, and no test tier here covers flai.
- Nothing is reported upstream for I-0001: TH-0035 asked for that only if the installed flai still refused.
- A separate flai defect seen on the way is I-0026: an epic can be created with touches that `flai edit` then refuses to change or clear.
- Not deployed to the story's kluster namespace: the request was refused because S-0024 and S-0025 held the 2 namespaces `kluster.agent_namespaces` allows. Neither criterion needs a running system, and the branch changes only files under `design/issues`.
