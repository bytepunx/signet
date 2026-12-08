---
id: S-0051
type: story
nature: remediation
title: "smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository"
status: done
owner: alex
created: 2026-12-07T23:52:33Z
updated: 2026-12-08T02:49:21Z
transitions:
  - to: ready
    at: 2026-12-08T01:18:45Z
    by: alex
  - to: in-progress
    at: 2026-12-08T01:18:49Z
    by: agent-S-0051
  - to: review
    at: 2026-12-08T01:20:02Z
    by: agent-S-0051
  - to: done
    at: 2026-12-08T02:49:21Z
    by: alex
tags: []
topics: [ci, github]
touches: [docs/operators/smoke-tests.md, design/issues/I-0013-smoke-images-yml-cannot-push-the-signet-echo-images-the-ghcr-io-packages-belong.md, design/issues/summary.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 77
  priced_by: harness
  turns:
    - day: 2026-12-08
      work: 20
  models:
    - model: claude-sonnet-5-5
      input: 46
      output: 7170
      cache_read: 2184585
      cache_write: 116700
      cost: 0.7571
  strategic:
    - kind: planner
      seconds: 98
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 60
          output: 199
          cache_read: 1945961
          cache_write: 204667
          cost: 0.1285
        - model: claude-sonnet-5-5
          input: 346
          output: 13933
          cache_read: 14273730
          cache_write: 1263990
          cost: 3.686
    - kind: orchestrator
      seconds: 69
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 29
          output: 271
          cache_read: 929993
          cache_write: 165760
          cost: 0.6988
cost_of_delay:
  inputs:
    time_lost_per_cycle: 30m
    by: flai
    at: 2026-12-07T23:52:33Z
  value: 0
  by: planner-S-0051
  at: 2026-12-07T23:54:59Z
forecast:
  duration: 10m
  delivery: 2026-12-08T00:47:00Z
  basis: "flai forecast: 114 s per unit of size over 3 done small remediation stories, size 5 (2 criteria, 3 touches), behind S-0050; delivery assumes the operator finalizes it at once."
  by: planner-S-0051
  at: 2026-12-07T23:54:59Z
finalized:
  by: alex
  at: 2026-12-08T01:18:38Z
---
# S-0051 smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository

## Goal

This story remediates [I-0013](../../../design/issues/I-0013-smoke-images-yml-cannot-push-the-signet-echo-images-the-ghcr-io-packages-belong.md), "smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0013 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0013 is closed with `flai issue close I-0013 --reason` saying what fixed it

## Tasks
- T-0188 Say in the smoke-test guide what access an echo package needs for the workflow to push it
- T-0191 Confirm that all five echo images push from main and close I-0013

## Notes

Cost of delay inputs set by flai from I-0013. time_lost_per_cycle 30m carried over from I-0013's Impact section. Its Impact time_lost_per_cycle was taken rather than the 7m derived from its cost and count.

### Planning

The cause is already gone. Run 42190668838 failed on its first attempt (2026-11-06). Its third attempt (2026-11-09) pushed all five images at the same commit. Later runs on `main`, up to 2026-12-07, pushed too. What is left is to write the access step in the operator guide and close I-0013. No code or workflow changes, and no test fits a package setting on ghcr.io.

| Touch | From |
|-------|------|
| `docs/operators/smoke-tests.md` | design: its `What you must set` section omits push access |
| `design/issues/I-0013-smoke-images-yml-cannot-push-the-signet-echo-images-the-ghcr-io-packages-belong.md` | layout: `flai issue close` writes it |
| `design/issues/summary.md` | layout: `flai issue close` regenerates it |

- `.github/workflows/smoke-images.yml` and `scripts/build-echo-images.sh` are left out: neither was at fault.
- `flai touches suggest` added nothing: its candidates are other issue files, changed together by chance.
- No folder touch and no `after`.
- Forecast: 10m stands, as `flai forecast` computed it from size 5. The delivery of 2026-12-08T00:47:00Z holds only if the story is finalized and pulled at once.
- Cost of delay: the value is 0 USD a week, not the 75 `flai cod` computes. That figure is the 30m input a week, a loss that stopped on 2026-11-09. The input is left as it was.
- Topics `ci` and `github` are those of the operator guide.
