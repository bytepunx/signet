---
id: T-0190
type: task
nature: improvement
title: Try an admin command against the story's kluster namespace
status: done
parent: S-0054
owner: alex
created: 2026-12-07T23:54:46Z
updated: 2026-12-08T02:52:37Z
transitions:
  - to: ready
    at: 2026-12-08T02:49:56Z
    by: agent-S-0054
  - to: in-progress
    at: 2026-12-08T02:49:56Z
    by: agent-S-0054
  - to: done
    at: 2026-12-08T02:52:37Z
    by: agent-S-0054
stream: S-0054
tags: [kluster]
touches: [docs/operators/kluster.md]
after: [T-0187]
usage:
  source: log
  seconds: 161
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 80
      output: 10830
      cache_read: 7268988
      cache_write: 76324
      cost: 1.1247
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

Deployed `s-0054` at `7a50d899b3cc` (job `S-0054-deploy-20261208T024911Z`, passed). CLI built from the worktree. Run over a port-forward to the admin port with `flai kluster exec`.

| Command | Account | Outcome |
|---------|---------|---------|
| `signet repo list` | `signet-admin` | Exit 0: `No repositories registered.` |
| `signet bundle push <scratch> --config-path config/` | `signet-admin` | Exit 0: `Sync complete`, 1 config file |
| `signet repo list` | `default` (control) | Exit 1: `PermissionDenied`, `s-0054:default is not authorized to administer signet` |
