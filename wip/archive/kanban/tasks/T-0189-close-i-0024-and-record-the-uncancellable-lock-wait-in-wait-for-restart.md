---
id: T-0189
type: task
nature: remediation
title: Close I-0024 and record the uncancellable lock wait in wait_for_restart
status: done
parent: S-0057
owner: alex
created: 2026-12-07T23:54:45Z
updated: 2026-12-08T02:49:17Z
transitions:
  - to: ready
    at: 2026-12-08T02:49:07Z
    by: agent-S-0057
  - to: in-progress
    at: 2026-12-08T02:49:07Z
    by: agent-S-0057
  - to: done
    at: 2026-12-08T02:49:17Z
    by: agent-S-0057
stream: S-0057
tags: [client-rust]
touches: [design/issues/I-0024-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md, design/issues/summary.md]
after: [T-0186]
usage:
  source: log
  seconds: 10
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 698
      cache_read: 118853
      cache_write: 6581
      cost: 0.0424
---
# T-0189 Close I-0024 and record the uncancellable lock wait in wait_for_restart

## Work

This waits for T-0186, because the issue is closed only once the fix and its test are committed.

- In the story's worktree, run `flai issue close I-0024 --reason` with `--commit`, saying that `watch_loop` now watches `cancel` while it opens the stream, and naming the test.
- `wait_for_restart` also ignores its `cancel` token once the debounce ends: it awaits `acquire_lock` alone, so a cancel does nothing while the replica is queued for the lock. This was found by reading while planning, and is not the cause I-0024 describes. Check it, and if it holds, record it with `flai issue new` rather than fixing it here.

## Done when

- I-0024 is closed with a reason that says what fixed it, and `design/issues/summary.md` no longer lists it as open.
- The lock wait is recorded in an issue, or the story's narrative says why there is nothing to record.

## Notes
