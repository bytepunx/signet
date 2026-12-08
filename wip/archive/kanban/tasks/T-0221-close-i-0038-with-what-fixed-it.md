---
id: T-0221
type: task
nature: remediation
title: Close I-0038 with what fixed it
status: done
parent: S-0063
owner: alex
created: 2026-12-07T23:56:54Z
updated: 2026-12-08T03:29:10Z
transitions:
  - to: ready
    at: 2026-12-08T03:24:08Z
    by: agent-S-0063
  - to: in-progress
    at: 2026-12-08T03:24:08Z
    by: agent-S-0063
  - to: done
    at: 2026-12-08T03:29:10Z
    by: agent-S-0063
stream: S-0063
tags: [server]
touches: [design/issues/I-0038-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md, design/issues/summary.md]
after: [T-0218, T-0219]
usage:
  source: log
  seconds: 302
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 4188
      cache_read: 672655
      cache_write: 21115
      cost: 0.1783
---
# T-0221 Close I-0038 with what fixed it

## Work

Run `flai issue close I-0038 --reason` in the story's worktree, saying that the server closes a workload connection at the client certificate's `NotAfter`, naming the ADR and the test, and the issues that hold what the other clients still lack.

It waits for T-0218, which is the fix, and for T-0219, whose issues the reason names and which also writes `design/issues/summary.md`.

## Done when

- I-0038 is closed with that reason, and `design/issues/summary.md` agrees.

## Notes
