---
id: T-0304
type: task
nature: remediation
title: Close I-0059 saying what was done and what stays with flai
status: done
parent: S-0081
owner: alex
created: 2026-12-09T18:26:05Z
updated: 2026-12-09T18:37:27Z
transitions:
  - to: ready
    at: 2026-12-09T18:37:22Z
    by: agent-S-0081
  - to: in-progress
    at: 2026-12-09T18:37:22Z
    by: agent-S-0081
  - to: done
    at: 2026-12-09T18:37:27Z
    by: agent-S-0081
stream: S-0081
tags: [issues]
touches: [design/issues/I-0059-flai-serve-s-kluster-deploy-of-a-story-that-needs-none-fails-at-the-up-step.md, design/issues/summary.md]
after: [T-0302]
usage:
  source: log
  seconds: 5
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 586
      cache_read: 132430
      cache_write: 5267
      cost: 0.0402
---
# T-0304 Close I-0059 saying what was done and what stays with flai

## Work

This task waits for T-0302, which waits for T-0300: the reason it gives names what those two wrote.

Run `flai issue close I-0059 --reason "<text>"`. The reason says that `scripts/kluster-ready.sh` lets a story's agent see a stopped daemon before the move to review, that the runbook in `docs/operators/kluster.md` and the rule in `design/conventions/work-management.md` say what to do, and that flai serve's deploy of a story that needs none, and its send-back when the daemon is down, stay flai's, for system-flow. Tick the story's second criterion with `criteria_tick` once it is closed.

## Done when

- `flai issue list` no longer lists I-0059 as open, and its record carries the reason.
- `design/issues/summary.md` is current, as `flai issue close` writes it.
- `flai check --strict` is clean.

## Notes
