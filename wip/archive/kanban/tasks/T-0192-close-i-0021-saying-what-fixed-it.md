---
id: T-0192
type: task
nature: improvement
title: Close I-0021, saying what fixed it
status: done
parent: S-0054
owner: alex
created: 2026-12-07T23:54:49Z
updated: 2026-12-08T02:53:01Z
transitions:
  - to: ready
    at: 2026-12-08T02:52:56Z
    by: agent-S-0054
  - to: in-progress
    at: 2026-12-08T02:52:56Z
    by: agent-S-0054
  - to: done
    at: 2026-12-08T02:53:01Z
    by: agent-S-0054
stream: S-0054
tags: [kluster]
touches: [design/issues/I-0021-the-kluster-deploy-grants-signet-admin-no-admin-permission-so-a-story-cannot.md, design/issues/summary.md]
after: [T-0190]
usage:
  source: log
  seconds: 5
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 4
      output: 567
      cache_read: 380507
      cache_write: 3995
      cost: 0.0589
---
# T-0192 Close I-0021, saying what fixed it

## Work

Waits for T-0190: the issue closes only once an admin command has run against a namespace.

In the story's worktree, run `flai issue close I-0021 --reason` with a reason that names the allowlist value `scripts/kluster-deploy.sh` now sets and the commands that ran, with `--commit`.

## Done when

- I-0021 has status `closed` with that reason, and `design/issues/summary.md` agrees, both committed on the story branch.

## Notes
