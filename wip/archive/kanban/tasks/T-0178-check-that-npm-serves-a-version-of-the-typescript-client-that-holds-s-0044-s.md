---
id: T-0178
type: task
nature: remediation
title: Check that npm serves a version of the TypeScript client that holds S-0044's change
status: done
parent: S-0047
owner: alex
created: 2026-12-07T21:23:03Z
updated: 2026-12-07T23:03:58Z
transitions:
  - to: ready
    at: 2026-12-07T21:28:14Z
    by: agent-S-0047
  - to: in-progress
    at: 2026-12-07T21:28:14Z
    by: agent-S-0047
  - to: done
    at: 2026-12-07T23:03:58Z
    by: agent-S-0047
stream: S-0047
tags: [client-typescript]
usage:
  source: log
  seconds: 187
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 42
      output: 12013
      cache_read: 2345767
      cache_write: 150390
      cost: 0.9563
---
# T-0178 Check that npm serves a version of the TypeScript client that holds S-0044's change

## Work

- Read what npm serves: `npm view @bytepunx/signet-client versions dist-tags`.
- Find the first `client-typescript/v*` tag that contains S-0044's commits, and its release run with `gh run list --workflow release-client-typescript.yml`.
- Fetch that version with `npm pack` into a new, empty scratch folder. Check that it holds what S-0044 added, such as `dist/x509source.js` and `dist/rotating-channel.js`. Run nothing from it.
- Write the version, the tag, and the run in the story's Notes.

When npm serves no such version, ask the operator on a thread on the story, with the failed run's error. Do not fix the workflow in this story: `flai release` tags only accepted work, so a fix in the repository could not publish before this story is accepted (I-0034). Such a fix is its own story, which also changes a file under `client-typescript/` so that it gets a tag.

This task changes no file in the repository.

## Done when

- The story's Notes name the version npm serves, its tag, its release run, and what in the package shows S-0044's change.
- The story's first criterion is ticked.

## Notes
