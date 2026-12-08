---
id: T-0199
type: task
nature: remediation
title: Check the rule against the three instances and the open stories, then close I-0034
status: done
parent: S-0062
owner: alex
created: 2026-12-07T23:55:00Z
updated: 2026-12-08T03:15:10Z
transitions:
  - to: ready
    at: 2026-12-08T03:14:59Z
    by: agent-S-0062
  - to: in-progress
    at: 2026-12-08T03:14:59Z
    by: agent-S-0062
  - to: done
    at: 2026-12-08T03:15:10Z
    by: agent-S-0062
stream: S-0062
tags: [release, planning]
touches: [design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md, design/issues/summary.md]
after: [T-0196]
usage:
  source: log
  seconds: 11
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 2032
      cache_read: 437627
      cache_write: 15516
      cost: 0.1243
---
# T-0199 Check the rule against the three instances and the open stories, then close I-0034

## Work

Waits for T-0196: the issue is closed on the rule that task writes.

Walk the three instances of I-0034 (S-0042, S-0044, S-0047) against the rule, and say in the story's Notes which sentence of it stops each one.

Read the acceptance criteria of every open story. Where one needs a publish, open a thread on that story proposing the wording. Change no other story.

Write in the story's Notes why no test reproduces the cause, or add one if a check that runs before a story is made ready turns out to be possible.

Close I-0034 with `flai issue close I-0034 --reason`, naming the rule. Say in the reason that flai itself still neither warns of such a criterion nor holds `after` until a publish.

## Done when

- The story's Notes answer each instance and say why there is a test or none.
- Each open story with a criterion that needs a publish has a thread, or the Notes say none has one.
- I-0034 is closed, `design/issues/summary.md` is regenerated, and `flai check --strict` scoped to the story passes.

## Notes
