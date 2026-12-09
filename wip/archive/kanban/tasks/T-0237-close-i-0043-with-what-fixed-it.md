---
id: T-0237
type: task
nature: remediation
title: Close I-0043 with what fixed it
status: done
parent: S-0067
owner: alex
created: 2026-12-09T00:38:58Z
updated: 2026-12-09T00:47:51Z
transitions:
  - to: ready
    at: 2026-12-09T00:47:46Z
    by: agent-S-0067
  - to: in-progress
    at: 2026-12-09T00:47:46Z
    by: agent-S-0067
  - to: done
    at: 2026-12-09T00:47:51Z
    by: agent-S-0067
stream: S-0067
tags: [kluster]
touches: [design/issues/I-0043-a-kluster-deploy-of-signet-runs-the-host-s-golden-path-check-whose-script.md, design/issues/summary.md]
after: [T-0235, T-0236]
usage:
  source: log
  seconds: 5
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 382
      cache_read: 168997
      cache_write: 4486
      cost: 0.0387
---
# T-0237 Close I-0043 with what fixed it

## Work

Second layer. It waits for T-0235, which gives the evidence that the cause is gone, and for T-0236, so that the issue closes on the finished story.

Close the issue from the story's worktree with `flai issue close I-0043 --reason "<reason>" --commit`. The reason says:

- flai no longer applies a host-wide checks list to any project (system-flow ADR-0341), and authstar keeps `golden-path` as its own host checks.
- signet's manifest names its own check since S-0066.
- The deploy job T-0235 ran, with its ID.
- The instance also saw checks run while the `checks` action was off. Say what is known: S-0066's deploys, made while it was off, are not reported to have run any. Do not claim more than the records show.

## Done when

- I-0043 is closed with that reason, and `design/issues/summary.md` no longer lists it as open.
- The change is committed on the story's branch.

## Notes
