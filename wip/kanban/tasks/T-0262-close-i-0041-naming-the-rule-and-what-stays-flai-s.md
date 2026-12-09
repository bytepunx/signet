---
id: T-0262
type: task
nature: improvement
title: Close I-0041, naming the rule and what stays flai's
status: done
parent: S-0068
owner: alex
created: 2026-12-09T00:41:02Z
updated: 2026-12-09T09:29:34Z
transitions:
  - to: ready
    at: 2026-12-09T09:29:10Z
    by: agent-S-0068
  - to: in-progress
    at: 2026-12-09T09:29:10Z
    by: agent-S-0068
  - to: done
    at: 2026-12-09T09:29:34Z
    by: agent-S-0068
stream: S-0068
tags: [issues]
touches: [design/issues/I-0041-a-flai-test-probe-in-a-scratch-folder-under-a-worktree-runs-the-real-suite.md, design/issues/summary.md]
after: [T-0259]
usage:
  source: log
  seconds: 24
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 21
      output: 2788
      cache_read: 945611
      cache_write: 30019
      cost: 0.2426
---
# T-0262 Close I-0041, naming the rule and what stays flai's

## Work

It waits for T-0259, since the closing reason names the rule it writes.

- Run `flai issue close I-0041 --reason`, saying that the project rule in `design/conventions/tooling.md` fixed it and that flai's choice of root is unchanged.
- Write the limit of criterion 1 in the story's Notes under `### Delivery`, as D-0063 does: the cause no longer occurs only while agents follow the rule, and no repository test was added because the behaviour is flai's.

## Done when

- I-0041 is closed with that reason and `design/issues/summary.md` agrees.
- The story's Notes state the limit of criterion 1.
- `flai check --strict` reports nothing for the story.

## Notes
