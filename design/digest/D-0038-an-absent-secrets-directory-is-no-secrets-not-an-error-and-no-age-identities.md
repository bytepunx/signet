---
id: D-0038
title: "An absent secrets directory is no secrets, not an error, and no age identities are loaded, so a config-only `signet bundle push` needs no age key"
kind: decision
sources: [S-0037]
topics: [bundle, gitops, cli, server]
paths: [server/internal/gitops/sync.go, server/internal/gitops/sync_test.go, server/internal/api/gitops.go, server/cmd/signet/bundle_cmd.go, server/docs/cli.md]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0038 An absent secrets directory is no secrets, not an error, and no age identities are loaded, so a config-only `signet bundle push` needs no age key

S-0037 added `signet bundle push --config-path`. `SyncFromDir` now stats the secrets directory before `loadIdentities`, so a config-only push needs no age key.

`TestSyncFromDir_MissingSecretsDir` had asserted an error for an absent directory. It now asserts an empty result, because S-0037's third criterion requires the opposite. `server/docs/cli.md` documents the behaviour.

Source: S-0037 (`wip/archive/agents/S-0037.md`, Decisions).
