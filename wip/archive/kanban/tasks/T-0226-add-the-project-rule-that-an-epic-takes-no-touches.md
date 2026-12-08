---
id: T-0226
type: task
nature: remediation
title: Add the project rule that an epic takes no touches
status: done
parent: S-0058
owner: alex
created: 2026-12-08T03:52:37Z
updated: 2026-12-08T03:52:53Z
transitions:
  - to: ready
    at: 2026-12-08T03:52:45Z
    by: agent-S-0058
  - to: in-progress
    at: 2026-12-08T03:52:45Z
    by: agent-S-0058
  - to: done
    at: 2026-12-08T03:52:53Z
    by: agent-S-0058
stream: S-0058
tags: [flai]
touches: [design/conventions/work-management.md]
after: [T-0211]
usage:
  source: log
  seconds: 8
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 7
      output: 2121
      cache_read: 389225
      cache_write: 14249
      cost: 0.1171
---
# T-0226 Add the project rule that an epic takes no touches

## Work

Second layer. It waits for T-0211, which shows what flai still does and that a hand edit clears the touches.

Add one rule under the project additions of `design/conventions/work-management.md`: give an epic no `touches`, and what to do with an epic that has some. Bump the file's `updated`.

## Done when

- The rule names both ways of creating an epic with touches, the way to clear them, and I-0026.

## Notes
