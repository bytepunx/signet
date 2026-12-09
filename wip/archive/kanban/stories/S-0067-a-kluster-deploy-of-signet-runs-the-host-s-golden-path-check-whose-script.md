---
id: S-0067
type: story
nature: remediation
title: A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed
status: done
owner: alex
created: 2026-12-09T00:36:51Z
updated: 2026-12-09T01:10:31Z
transitions:
  - to: ready
    at: 2026-12-09T00:42:25Z
    by: alex
  - to: in-progress
    at: 2026-12-09T00:42:32Z
    by: agent-S-0067
  - to: review
    at: 2026-12-09T00:48:27Z
    by: agent-S-0067
  - to: done
    at: 2026-12-09T01:10:31Z
    by: alex
tags: []
topics: [kluster]
touches: [design/issues/I-0043-a-kluster-deploy-of-signet-runs-the-host-s-golden-path-check-whose-script.md, design/issues/summary.md, docs/operators/kluster.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 361
  priced_by: harness
  turns:
    - day: 2026-12-09
      hand_edits: 2
      work: 42
  models:
    - model: claude-sonnet-5-5
      input: 92
      output: 14188
      cache_read: 6271974
      cache_write: 166482
      cost: 1.4352
  strategic:
    - kind: planner
      seconds: 136
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 176
          output: 823
          cache_read: 5253776
          cache_write: 422740
          cost: 0.345
        - model: claude-sonnet-5-5
          input: 86
          output: 17780
          cache_read: 2703167
          cache_write: 469400
          cost: 1.1236
    - kind: orchestrator
      seconds: 60
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 28
          output: 379
          cache_read: 747538
          cache_write: 130204
          cost: 0.5686
cost_of_delay:
  inputs:
    time_lost_per_cycle: 5m
    by: flai
    at: 2026-12-09T00:36:51Z
  value: 0
  by: planner-S-0067
  at: 2026-12-09T00:39:08Z
forecast:
  duration: 10m
  delivery: 2026-12-09T02:04:00Z
  basis: "flai forecast gives 5m (54 s per unit of size over 6 remediation stories, size 5); doubled for the one kluster deploy and teardown the story waits on, which took S-0066 about 2m to 8m per deploy."
  by: planner-S-0067
  at: 2026-12-09T00:39:08Z
finalized:
  by: alex
  at: 2026-12-09T00:42:23Z
---
# S-0067 A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed

## Goal

This story remediates [I-0043](../../../design/issues/I-0043-a-kluster-deploy-of-signet-runs-the-host-s-golden-path-check-whose-script.md), "A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0043 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0043 is closed with `flai issue close I-0043 --reason` saying what fixed it

## Tasks
- T-0235 Show that a kluster deploy of S-0067 runs signet's own check and no golden-path
- T-0236 Say in the kluster guide that a host's own checks are per project and how to see which apply
- T-0237 Close I-0043 with what fixed it

## Notes

Cost of delay inputs set by flai from I-0043. time_lost_per_cycle 5m: 5m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-12-08T02:59:31Z, 0.9 days before this story; under one cycle counts as one).

### Planning

Planned on 2026-12-09.

Proposed solution: the cause is already gone, so the story verifies that, documents it, and closes the issue. No code changes.

- `flai serve checks show` for signet names the manifest's `checks:` (`kluster`), and no `golden-path`. The `checks` action is on.
- authstar keeps `golden-path` as its own host checks, and a host-wide list now reaches no project (`flai serve checks --help`, system-flow ADR-0341).
- S-0066 gave signet its own check. flai serve running that check itself had not been seen when S-0066 closed, and T-0235 shows it.
- No test in signet fits: the cause was in how flai picked the list.

Touches:

- `design/issues/I-0043-a-kluster-deploy-of-signet-runs-the-host-s-golden-path-check-whose-script.md`: design, the second criterion.
- `design/issues/summary.md`: layout, `flai issue close` rewrites it.
- `docs/operators/kluster.md`: layout, its "When flai runs the checks" section.

The co-change suggestions are other issue files, and none is taken. There is no folder touch.

No `after`: what this story reads from S-0066 is on main already.

Forecast: 10m. flai gives 5m, and the deploy and teardown the story waits on add to that. Delivery is flai's 2026-12-09T01:59:00Z, plus the 5m.

Cost of delay value: 0 USD a week. flai cod gives 12.50 USD a week from the 5m input, but the failure no longer happens, so waiting loses no time. The input is unchanged.

### Verification

Criterion 1 is met by flai's change, not by one in signet. It was observed on 2026-12-09: deploy job `S-0067-deploy-20261209T004313Z` ran signet's `kluster` check alone, and it passed (T-0235).

- No test goes with it. The cause was in how flai picked the list of checks, and no tier here covers flai (D-0045). The failure was not reproduced again: that needs a host-wide list, which is the operator's setting and refuses every project's checks.
- Not explained: why the S-0054 job ran checks while the `checks` action was listed as off. The journal records no checks run for the three deploys of S-0066, made while it was off.
