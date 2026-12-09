# signet

[![CI](https://github.com/bytepunx/signet/actions/workflows/ci.yml/badge.svg)](https://github.com/bytepunx/signet/actions/workflows/ci.yml)

**Configuration and secrets management for Kubernetes, built on SPIFFE/SPIRE workload identity.**

signet gives every workload in your cluster a secure, zero-long-lived-credential way to fetch
the secrets and configuration it needs — authenticated by *what the workload is* (its SPIFFE
identity), not by a token it has to be handed, rotate, and protect. Secrets live in git,
encrypted with [SOPS](https://github.com/getsops/sops) and [age](https://github.com/FiloSottile/age);
signet decrypts them once, on the server side, and re-encrypts each one under its own key before
it ever touches disk.

A workload asking for its *own* namespace and service account's secrets needs **zero
configuration**: access is granted by the exact-match convention on its SPIFFE identity.
Cross-service access is the only case that needs an explicit policy. How signet compares with
Kubernetes Secrets, Vault, External Secrets, cloud secret managers, and bare SOPS is in the
[server README](server/README.md#why-signet).

## Key features

- **SPIFFE/SPIRE workload identity** — mTLS with short-lived SVIDs; no long-lived credential to
  leak or rotate.
- **Convention-first authorization** — a workload's own secrets need no policy;
  [explicit policies](server/docs/policies.md) handle everything else.
- **Envelope encryption** — DEK → KEK → master key, AES-256-GCM with AAD binding.
- **Git as source of truth** — SOPS/age-encrypted secrets in a repo, synced on webhook push and
  by periodic reconciliation.
- **No forced cloud/KMS dependency** — Shamir's Secret Sharing, an operator-held key, or a
  Kubernetes Secret unseal the master key, air-gapped included.
- **Live updates** — watch a secret, a config document, or a whole service bundle over gRPC
  streaming instead of polling.
- **Coordinated rolling restarts** — a [distributed restart lock](server/docs/restart-lock.md)
  lets replicas restart one at a time when a bundle changes.
- **Tamper-evident audit log** — every access, permitted or denied, HMAC-chained and forwarded
  out of the cluster.

## Getting started

New to signet? **[Getting Started](server/docs/getting-started.md)** is a ~30 minute
walkthrough from a bare cluster to a workload retrieving its first secret: deploy SPIRE,
install signet, unseal it, register a repo, read a secret. The short version:

### 1. Install the server

```bash
helm install signet oci://ghcr.io/bytepunx/charts/signet \
  --namespace signet --create-namespace \
  --set signet.trustDomain=<your-trust-domain> \
  --set signet.existingSecret=signet-secrets
```

Every chart value is in [Installation](server/docs/installation.md). Pin a release with
`--version X.Y.Z`.

### 2. Install the operator CLI

The `signet` CLI initializes, unseals, and administers the server (Linux/macOS, amd64/arm64):

```bash
curl -fsSL https://raw.githubusercontent.com/bytepunx/signet/main/install.sh | bash
```

This downloads the newest `server/v*` release to `/usr/local/bin/signet` and verifies its
checksum. Pin a version with `SIGNET_VERSION=X.Y.Z`, or with Go:
`go install github.com/bytepunx/signet/server/cmd/signet@server/vX.Y.Z`. Usage is in the
[CLI Reference](server/docs/cli.md).

### 3. Add a client to your workload

Workloads talk to signet over SPIFFE mTLS with one of the client libraries. Each connects
through the node's SPIRE agent, rotates its SVID on its own, and offers the coordinated-restart
helpers.

| Language | Install | Guide |
|----------|---------|-------|
| Go | `go get github.com/bytepunx/signet/client-go@vX.Y.Z` | [client-go](client-go/README.md) |
| Rust | `cargo add signet-client --features spiffe-workload` | [client-rust](client-rust/README.md) |
| Python | `pip install "signet-client[workload]"` | [client-python](client-python/README.md) |
| TypeScript / Node | `npm install @bytepunx/signet-client` | [client-typescript](client-typescript/README.md) |
| C# / .NET | `dotnet add package Signet.Client` | [client-csharp](client-csharp/README.md) |
| Elixir / Erlang | `{:signet_client, "~> 0.1"}` in `mix.exs` deps | [client-elixir](client-elixir/README.md), [users guide](docs/users/elixir-client.md) |

Reading a secret, in Go:

```go
conn, closer, err := signet.DialWorkload(ctx, "signet.internal:8443",
    "unix:///run/spire/sockets/agent.sock", "example.org")
if err != nil {
    log.Fatal(err)
}
defer conn.Close()
defer closer()

resp, err := signet.SecretsClient(conn).GetSecret(ctx, &signetv1.GetSecretRequest{
    Namespace: "default",
    Service:   "example",
    Name:      "api-key",
})
```

Each client's README has the same example in its language, plus admin access with a bearer
token. What happens when an SVID expires mid-connection is in the
[users guide](docs/users/index.md).

## Documentation

| Document | Covers |
|----------|--------|
| [Getting Started](server/docs/getting-started.md) | Zero to first secret: deploy SPIRE, install signet, unseal, register a repo |
| [Installation](server/docs/installation.md) | Prerequisites, the Helm chart, every configuration value |
| [CLI Reference](server/docs/cli.md) | `init`, `unseal`, `seal`, `status`, `sops-key`, `repo`, `config` |
| [Secrets Workflow](server/docs/secrets-workflow.md) | SOPS/age end to end, from generating a key to a workload reading the value |
| [Configuration Values](server/docs/configuration.md) | Non-secret config (feature flags, endpoints) alongside secrets |
| [Access Policies](server/docs/policies.md) | The convention-first model and explicit cross-service policies |
| [Coordinated Rolling Restarts](server/docs/restart-lock.md) | The distributed restart lock and why it exists |
| [Users](docs/users/index.md), [Operators](docs/operators/index.md), [Contributors](docs/contributors/index.md) | Guides per audience: clients, releases and the kluster, building and testing each component |

## Repository layout

signet is a mono-repo. Each component is built, tested, and released on its own, with tags of
the form `<component>/vX.Y.Z`.

| Path | What |
|------|------|
| [`server/`](server/README.md) | `signetd`, the `signet` CLI, the Helm chart |
| [`proto/`](proto/README.md) | The gRPC/protobuf schema, also on the Buf Schema Registry as `buf.build/bytepunx/signet-proto` |
| `client-*/` | The client libraries above |

This repository follows the [system-flow](https://github.com/bytepunx/system-flow) standard.

| Where | What |
|-------|------|
| [`design/`](design/README.md) | Internal design: decisions, living system design, technology |
| [`docs/`](docs/README.md) | Documentation for users, operators, and contributors |
| [`wip/`](wip/README.md) | Work in process: board, items, agent narratives |
| `CLAUDE.md` | How agents work in this repo |

Dashboard: `flai dashboard` then open <http://localhost:4242>.
