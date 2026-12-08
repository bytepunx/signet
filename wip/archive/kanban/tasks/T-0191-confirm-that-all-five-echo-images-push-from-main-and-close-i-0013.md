---
id: T-0191
type: task
nature: remediation
title: Confirm that all five echo images push from main and close I-0013
status: done
parent: S-0051
owner: alex
created: 2026-12-07T23:54:47Z
updated: 2026-12-08T01:19:39Z
transitions:
  - to: ready
    at: 2026-12-08T01:19:35Z
    by: agent-S-0051
  - to: in-progress
    at: 2026-12-08T01:19:35Z
    by: agent-S-0051
  - to: done
    at: 2026-12-08T01:19:39Z
    by: agent-S-0051
stream: S-0051
tags: [ci]
touches: [design/issues/I-0013-smoke-images-yml-cannot-push-the-signet-echo-images-the-ghcr-io-packages-belong.md, design/issues/summary.md]
after: [T-0188]
usage:
  source: log
  seconds: 4
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 377
      cache_read: 114998
      cache_write: 6143
      cost: 0.0399
---
# T-0191 Confirm that all five echo images push from main and close I-0013

## Work

This task waits for T-0188, because the close reason names the guide that task writes.

Confirm with `gh run list --workflow smoke-images.yml` and `gh run view` that each of the five images has been pushed from `main` since the failure. The planner saw this on 2026-12-07:

- Run 42190668838 failed on its first attempt (2026-11-06). Its third attempt (2026-11-09) passed for all five at the same commit, so what changed was outside the repository.
- Later runs on `main` pushed again: 47709500828 (Go among them) and 47910130416.

No test fits: the cause was a package setting on ghcr.io, and the workflow's own push is what checks it. Do not run the workflow by hand just to check, since that pushes `latest` images.

Then close the issue from the story's worktree with `flai issue close I-0013 --reason "<reason>" --commit`. The reason names the runs and the guide. If an image's newest push failed, close nothing and ask on a thread on the story.

## Done when

- I-0013 is `closed`, with a reason that says what fixed it.
- `design/issues/summary.md` no longer lists it.

## Notes
