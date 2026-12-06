---
id: T-0120
type: task
nature: remediation
title: SyncFromDir treats an absent secrets directory as no secrets
status: done
parent: S-0037
owner: alex
created: 2026-12-06T08:24:29Z
updated: 2026-12-06T08:46:48Z
transitions:
  - to: ready
    at: 2026-12-06T08:29:59Z
    by: agent-S-0037
  - to: in-progress
    at: 2026-12-06T08:29:59Z
    by: agent-S-0037
  - to: done
    at: 2026-12-06T08:46:48Z
    by: agent-S-0037
stream: S-0037
tags: [server]
touches: [server/internal/gitops/sync.go, server/internal/gitops/sync_test.go]
usage:
  source: log
  seconds: 1009
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 7
      output: 1113
      cache_read: 486086
      cache_write: 8718
      cost: 0.0946
---
# T-0120 SyncFromDir treats an absent secrets directory as no secrets

## Work

`Syncer.SyncFromDir` in `server/internal/gitops/sync.go` walks `secretsDir` and returns the walk error when the directory does not exist, so `SyncBundle` answers a bundle that holds config and no secrets with `sync: walk secrets dir: ... no such file or directory` (code Internal). It also calls `loadIdentities` first, which fails on an instance with no age key even when there is nothing to decrypt.

Before `loadIdentities`, stat `secretsDir`. When it does not exist, return `&SyncResult{SHA: headSHA}` and no error, as `SyncConfigFromDir` already does for a missing config directory. Any other stat or walk error still fails. Leave the delete, dedup, and audit behaviour as it is.

In `server/internal/gitops/sync_test.go` (the existing helpers `newSyncableStore` and `sopsEncrypt` are there):

- `SyncFromDir` on a directory with no `secrets/` returns a result with zero added, updated, and deleted, and no error.
- A bundle directory holding only `config/<ns>/<svc>.yaml`: `SyncFromDir` then `SyncConfigFromDir` store the config, and a second pair of calls for the same content stores nothing new (count of audit entries and config version unchanged), which is acceptance criterion 2.

Waits for no task: it touches only the syncer.

## Done when

- A config-only directory passes through `SyncFromDir` without error and without a secrets key being needed.
- A second sync of the same config stores nothing new, shown by a test.
- A directory with secrets still syncs as before; the existing `internal/gitops` tests pass.

## Notes
