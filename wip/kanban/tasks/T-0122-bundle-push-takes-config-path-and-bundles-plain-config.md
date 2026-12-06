---
id: T-0122
type: task
nature: feature
title: bundle push takes --config-path and bundles plain config
status: done
parent: S-0037
owner: alex
created: 2026-12-06T08:24:36Z
updated: 2026-12-06T08:46:50Z
transitions:
  - to: ready
    at: 2026-12-06T08:29:59Z
    by: agent-S-0037
  - to: in-progress
    at: 2026-12-06T08:29:59Z
    by: agent-S-0037
  - to: done
    at: 2026-12-06T08:46:50Z
    by: agent-S-0037
stream: S-0037
tags: [server, cli]
touches: [server/cmd/signet/bundle_cmd.go, server/cmd/signet/bundle_cmd_test.go]
usage:
  source: log
  seconds: 1011
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 9
      output: 1452
      cache_read: 633866
      cache_write: 11369
      cost: 0.1234
---
# T-0122 bundle push takes --config-path and bundles plain config

## Work

In `server/cmd/signet/bundle_cmd.go`:

- Move the tarball build out of `RunE` into a function, such as `buildBundleArchive(tree, secretsPath, configPath string) (archive []byte, secrets, configs int, err error)`, so a test can call it without a server. It writes the `.yaml` files under the secrets prefix and, when `configPath` is not empty, those under the config prefix, each once, with the same tar header as now. A `configPath` that overlaps `secretsPath` is an error.
- Add `--config-path` (default empty, no config). When set, send it as `SyncBundleHeader.config_path` next to `secrets_path`. Describe it in the flag's help and in the command's `Long` text, with a second example that pushes config.
- Replace the single "no .yaml files found" failure: fail only when neither prefix yields a file, and name each prefix that was searched in the message. A push with config files and no secrets succeeds. The "Bundled" line reports the secrets and config counts.
- Print `resp.GetConfigsSynced()` in the result next to the secrets counts, so a config-only push shows what it did.

Create `server/cmd/signet/bundle_cmd_test.go`. Build a real repository with go-git in `t.TempDir()`, commit files, and call `buildBundleArchive` on the HEAD tree; read the tar back and check:

- a repo with secrets and config: both sets are in the archive, other files and non-`.yaml` files are not;
- a repo with config only and `--secrets-path` left at `secrets/`: succeeds with zero secrets;
- a repo with secrets only and no config path: as before;
- neither found: the error names both paths.

Waits for no task: it is tested without a server. The server tasks of this story make the other end accept a config-only bundle.

## Done when

- `signet bundle push --help` lists `--config-path` and says what it does.
- The four tests pass and the existing `cmd/signet` tests pass.
- With `--config-path` set, the header carries it; with it unset, the header and archive are as before.

## Notes
