---
id: T-0159
type: task
nature: remediation
title: "Publish TypeScript with an npm that does trusted publishing, and fail C# early without NUGET_USER"
status: done
parent: S-0042
owner: alex
created: 2026-12-07T01:38:20Z
updated: 2026-12-07T01:46:20Z
transitions:
  - to: ready
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: in-progress
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: done
    at: 2026-12-07T01:46:20Z
    by: agent-S-0042
stream: S-0042
tags: []
touches: [".github/workflows/release-client-typescript.yml", ".github/workflows/release-client-csharp.yml", scripts/test-release-workflows.sh, client-typescript/package.json, client-typescript/README.md, client-csharp/README.md]
usage:
  source: log
  seconds: 476
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 9
      output: 3877
      cache_read: 967720
      cache_write: 24513
      cost: 0.2294
---
# T-0159 Publish TypeScript with an npm that does trusted publishing, and fail C# early without NUGET_USER

## Work

The TypeScript workflow publishes with npm 10.9.9, which cannot use OIDC trusted publishing (11.5.1 or later), so the registry answers 404. Install a pinned npm 11. The C# workflow reads the secret `NUGET_USER`, which does not exist: check for it before the tests and say what to set. Change something true in both component folders so the next publish tags them.

Waits for no task.

## Done when

- A script test fails against the old workflows and passes against the new ones

## Notes
