---
id: T-0181
type: task
nature: remediation
title: Close I-0035 with what fixed it
status: done
parent: S-0049
owner: alex
created: 2026-12-07T21:29:03Z
updated: 2026-12-07T21:38:54Z
transitions:
  - to: ready
    at: 2026-12-07T21:38:52Z
    by: agent-S-0049
  - to: in-progress
    at: 2026-12-07T21:38:52Z
    by: agent-S-0049
  - to: done
    at: 2026-12-07T21:38:54Z
    by: agent-S-0049
stream: S-0049
tags: [client-typescript]
touches: [design/issues/I-0035-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md, design/issues/summary.md]
after: [T-0180]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 494
      cache_read: 126888
      cache_write: 4865
      cost: 0.0364
---
# T-0181 Close I-0035 with what fixed it

## Work

Run `flai issue close I-0035 --reason` in the story's worktree, saying what T-0180 changed in `package.json` and which test holds it. Say too that the change reaches npm with the next `client-typescript` release, and that versions already published keep the files.

This task waits for T-0180: the reason names its fix and its test.

## Done when

- I-0035 is closed with a reason that names the fix and the test.
- `design/issues/summary.md` no longer lists I-0035 as open.
- `flai check --strict` reports nothing on either file.

## Notes
