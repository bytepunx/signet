---
id: T-0190
type: task
nature: improvement
title: Try an admin command against the story's kluster namespace
status: backlog
parent: S-0054
owner: alex
created: 2026-12-07T23:54:46Z
updated: 2026-12-07T23:54:46Z
transitions: []
stream: S-0054
tags: [kluster]
touches: [docs/operators/kluster.md]
after: [T-0187]
---
# T-0190 Try an admin command against the story's kluster namespace

## Work

Waits for T-0187, whose grant and documented steps this tries.

Deploy the story's namespace at the committed head, with `flai kluster deploy S-0054 --job` or the MCP tool `kluster_deploy`. Build the `signet` CLI from the worktree. Following `docs/operators/kluster.md`, create a `signet-admin` token with audience `signet`, port-forward to the release's admin port, and run `signet repo list` and the `signet bundle push --config-path config/` that I-0021 records. Correct the documented steps where they differ from what worked.

Keep the token out of the repository, the narrative, and the notes. If the namespace cannot be deployed, block the task and ask on a thread rather than rest the result on the script test alone.

## Done when

- Neither command is refused with `PermissionDenied`, and the notes below record each command's outcome.
- `docs/operators/kluster.md` matches the steps that worked.

## Notes
