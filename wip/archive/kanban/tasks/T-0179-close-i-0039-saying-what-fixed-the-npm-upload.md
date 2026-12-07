---
id: T-0179
type: task
nature: remediation
title: Close I-0039 saying what fixed the npm upload
status: done
parent: S-0047
owner: alex
created: 2026-12-07T21:23:08Z
updated: 2026-12-07T22:51:51Z
transitions:
  - to: ready
    at: 2026-12-07T22:51:49Z
    by: agent-S-0047
  - to: in-progress
    at: 2026-12-07T22:51:49Z
    by: agent-S-0047
  - to: done
    at: 2026-12-07T22:51:51Z
    by: agent-S-0047
stream: S-0047
tags: [client-typescript, docs]
touches: [design/issues/I-0039-client-typescript-releases-fail-with-e404-at-npm-publish-so-npm-still-serves-0.md, design/issues/summary.md]
usage:
  source: log
  seconds: 2
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 1
      output: 333
      cache_read: 64978
      cache_write: 4166
      cost: 0.0265
---
# T-0179 Close I-0039 saying what fixed the npm upload

## Work

This waits for T-0178, which finds the version and the release run that the closing reason names.

- Find what fixed the upload. Only the operator sees the settings on npmjs.com, so take it from what they wrote on a thread, or ask on a thread on the story. The missing trusted publisher is the likely cause, not a confirmed one.
- Close the issue in the story's worktree with `flai issue close I-0039`, giving as the reason what was changed and the version that then uploaded. Write no bare URL in the reason (I-0036).
- When the cause is not the one `docs/operators/release.md` gives for `E404` on npm, correct the runbook. Otherwise leave it.
- Change nothing under `client-typescript/`: that would cut another release.

## Done when

- I-0039 is closed, its reason says what fixed the upload, and `design/issues/summary.md` matches.
- `docs/operators/release.md` does not contradict that cause.
- The story's second criterion is ticked.

## Notes
