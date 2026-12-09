---
title: System overview
updated: 2026-12-09
status: active
topics: [all]
---

# System overview

SPIFFE-based configuration and secrets distribution for Kubernetes

## Parts

signet is one mono-repo. Each part is a folder with its own build and tests.

```mermaid
flowchart LR
    proto["proto/<br>gRPC schema"] -->|generates stubs| server["server/<br>signetd and signet CLI"]
    proto -->|generates stubs| clients["client-*/<br>Go, Python, TypeScript,<br>Rust, C#, Elixir"]
    clients -->|SecretsService, mTLS with SVID| server
```

- `server/` is the service, `signetd`, and the `signet` operator CLI.
- `proto/` holds only `.proto` sources and buf configuration; every other part builds against it.
- `client-*/` are the six client libraries workloads use to fetch secrets and watch for changes.
- A channel from the Python client's `dial_workload` holds one connection per SVID, so it follows rotation without being dialed again ([ADR-0007](../adrs/0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md)).
- A Python channel's TLS runs in a bridge inside the process, so that signet's certificate, which has only a SPIFFE URI, is accepted and its SPIFFE ID is checked ([ADR-0010](../adrs/0010-the-python-workload-client-makes-its-tls-connection-to-signet-in-a-bridge-that.md)).
- The admin web interface is planned, not built; see [admin.md](admin.md).
- A workload connection lasts no longer than the client certificate it was authenticated with: the server closes it at the expiry, and the workload connects again with a new SVID ([ADR-0004](../adrs/0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md)).
- The Go, Python, Rust, C#, and Elixir clients end a workload connection one second before either end's certificate chain expires, and make no handshake with an expired SVID ([ADR-0009](../adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md)).
- A bundle watch carries a revision of the bundle, sent when it opens and with each change, so a client that reopens a watch reports a change made while it was closed ([ADR-0006](../adrs/0006-signet-sends-a-bundle-s-revision-when-a-watch-opens-and-with-each-change-and-a.md)).
- `GetServiceBundle` returns the same revision, computed from the rows the fetch read. A caller hands it to the watch it starts, which treats it as the last revision it saw, so a change made after the fetch is reported when the watch first opens. A watch started with none signals nothing on its first open ([ADR-0011](../adrs/0011-getservicebundle-returns-the-bundle-s-revision-and-a-caller-hands-it-to-the.md)).

## Principles

- Files are the database.
- Defer detail until work is next up.
- Keep `wip/agents` current so any agent can resume.

## Decisions

- **The admin web interface is not a sub-project yet** (S-0018, 2026-11-06). `admin/` held a README and a CLAUDE.md and no code, and no story scheduled it, so a registered `sveltekit` component could be tagged and released empty (ADR-0001 retired `client-erlang` for the same reason). `admin` is removed from `system-flow.yaml`, `admin/` is deleted, and the plan is kept in [admin.md](admin.md). Scaffolding it is a separate epic.
- **The convention files merge by union** (S-0064, 2026-12-08). Two stories that each added a project rule conflicted at the end of the file. Union keeps both, and can drop a line the two share, so a changed convention file is read after a sync ([ADR-0005](../adrs/0005-the-convention-files-merge-by-union-so-two-stories-project-rules-never-conflict.md)).
- **A dialed Elixir channel holds one connection per SVID** (S-0072, 2026-12-09). The channel `Signet.Workload.connect` returns follows the SVID's rotation: it opens a connection for each new SVID and closes the older ones before theirs expire ([ADR-0008](../adrs/0008-a-dialed-elixir-workload-channel-holds-one-connection-per-svid-under-a-grpc.md)).
