---
title: Elixir and Erlang/OTP
updated: 2026-12-08
status: active
topics: [client-elixir, elixir]
---

# Elixir and Erlang/OTP

| | |
|---|---|
| Version | Elixir 1.19.6 on Erlang/OTP 28.5.0.8 |
| Used in | `client-elixir/` |
| Image | `hexpm/elixir:1.19.6-erlang-28.5.0.8-debian-bookworm-20261020-slim`, pinned in `client-elixir/Dockerfile` |

## Why

The Elixir client exists so BEAM services can reach signet with the same SPIFFE mTLS and
bearer-token access the other five clients have. Erlang/OTP's `ssl` application is the
reason the SPIFFE path works at all without a third-party SPIFFE library: `verify_fun`
gives the client a hook on the peer certificate after chain validation, where it checks
the server's SPIFFE ID against the trust domain, and `server_name_indication: :disable`
turns off the hostname check an X.509-SVID can never pass. grpc-python has no such hook,
which is why the Python client's workload path does not work.

OTP 28 is the current major; nothing older is needed, and the toolchain is only ever run
inside the pinned image, never on a host, so there is no compatibility range to keep.

## Building and testing

The scripts under `scripts/` run the toolchain image, and `deps/`, `_build/`, and
`lib/gen/` live on the host, gitignored. `scripts/elixir-lock.sh` lets one Elixir script
run at a time in a worktree, so concurrent `flai test` runs cannot corrupt those folders
(I-0012). The lock is `.flai-cache/locks/client-elixir` under the worktree's root. A
second run waits for it, up to `SIGNET_ELIXIR_LOCK_TIMEOUT` seconds (default 3600).

The containers run as the caller (`scripts/elixir-container.sh`), so those folders are
the caller's and a worktree holding them can be removed (I-0017). `HOME` and `HEX_HOME`
point into the container's `/tmp`. Folders that earlier runs left owned by root are given
back automatically: when another user owns files in them, the next run first hands them
to the caller from one container run as root. Rootless or user-namespace-remapped Docker
is not handled.

A run that is killed leaves nothing to unlock: the next run sees that its process is gone
and takes the lock over. A `SIGKILL` can still leave its container running and `deps/`
half fetched. Wait for that container or stop it
(`docker ps --filter ancestor=signet-client-elixir:toolchain` lists it, with those of
other worktrees). If a later run still fails to compile, remove `deps/` and `_build/`, at
the repository root:

```sh
rm -rf client-elixir/deps client-elixir/_build
```

The toolchain image is built only when it is missing, when `client-elixir/Dockerfile`
changed since it was built, or when `SIGNET_REBUILD=1`
(`scripts/ensure-client-elixir-image.sh`). A run with a current image needs no registry.

A build or pull that is needed can still hang in an unattended session, in Docker
Desktop's credential helper
([I-0003](../issues/I-0003-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is-unreachable-although-the-toolchain-image-exists-locally.md)).
The workaround is to point `DOCKER_CONFIG` at a folder whose `config.json` is `{}`, for
that command only. The command then has no registry login. For the build, at the
repository root:

```sh
config="$(mktemp -d)" && echo '{}' >"$config/config.json"
DOCKER_CONFIG="$config" scripts/ensure-client-elixir-image.sh
```

Changing `~/.docker/config.json` is the operator's choice. No script changes it.

## Alternatives considered

- Installing Elixir on the host: refused by `design/conventions/safety.md`. The toolchain
  image and `scripts/test-client-elixir.sh` replace it.
- An Erlang (rebar3) client instead: the BEAM gRPC ecosystem's typed stubs come from
  `protoc-gen-elixir`; an Erlang application can call the Elixir client's modules.
