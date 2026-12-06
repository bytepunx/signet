---
id: T-0121
type: task
nature: remediation
title: validateBundleScope accepts a bundle with no secrets directory
status: done
parent: S-0037
owner: alex
created: 2026-12-06T08:24:32Z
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
touches: [server/internal/api/gitops.go, server/internal/api/gitops_test.go]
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
# T-0121 validateBundleScope accepts a bundle with no secrets directory

## Work

For a SPIFFE-authenticated caller, `SyncBundle` calls `validateBundleScope` in `server/internal/api/gitops.go`, whose `walk` returns the walk error when `secretsPath` (or `configPath`) names a directory the bundle does not hold. A config-only push from a workload is therefore rejected with an Internal error, and so is a secrets-only push that names a `--config-path` with no files. In `walk`, treat a root that does not exist as empty: stat `base` first and return nil on `os.IsNotExist`; any other error still fails. The scope check of every file that does exist stays as it is.

In `server/internal/api/gitops_test.go`, next to the existing `TestValidateBundleScope_*` tests (which use `writeYAML` and `scopeCheckerFunc`):

- a bundle with only `config/<ns>/<svc>.yaml` and `secretsPath` `secrets/` passes, and the checker is called once for the config file;
- a bundle with only secrets and a `configPath` with no directory passes;
- an out-of-scope config file is still rejected, with `PermissionDenied`.

Waits for no task: the tests build their directory by hand.

## Done when

- The three tests pass, and the first two fail on the code before the change.
- The existing `internal/api` tests pass.

## Notes
