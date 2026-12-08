---
id: T-0214
type: task
nature: improvement
title: Close I-0031, naming the rule and what stays flai's
status: done
parent: S-0061
owner: alex
created: 2026-12-07T23:55:19Z
updated: 2026-12-08T03:16:17Z
transitions:
  - to: ready
    at: 2026-12-08T03:16:15Z
    by: agent-S-0061
  - to: in-progress
    at: 2026-12-08T03:16:15Z
    by: agent-S-0061
  - to: done
    at: 2026-12-08T03:16:17Z
    by: agent-S-0061
stream: S-0061
tags: [issues]
touches: [design/issues/I-0031-flai-issue-close-cannot-find-an-issue-still-uncommitted-in-the-main-checkout-so.md, design/issues/summary.md]
after: [T-0212]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 3
      output: 916
      cache_read: 153478
      cache_write: 4626
      cost: 0.043
---
# T-0214 Close I-0031, naming the rule and what stays flai's

## Work

Close I-0031 in the story's worktree with `flai issue close I-0031 --reason "<reason>" --commit`. The reason names the project rule, and says that flai is unchanged: it reads only the checkout it runs in, which system-flow records as its I-0427.

It waits for T-0212, whose rule the reason names.

## Done when

- I-0031 is closed with that reason, and `design/issues/summary.md` no longer lists it as open.

## Notes
