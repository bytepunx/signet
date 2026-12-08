---
id: D-0028
title: The Elixir scripts build the toolchain image only when it is missing or stale, through scripts/ensure-client-elixir-image.sh, so a stalled registry cannot fail a run
kind: cause
sources: [I-0002, S-0021, I-0003, S-0050]
topics: [elixir, client-elixir, docker, scripts]
paths: [scripts/ensure-client-elixir-image.sh, scripts/test-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/publish-client-elixir.sh, scripts/test-ensure-client-elixir-image.sh, client-elixir/Dockerfile]
date: 2026-11-06
status: absorbed
absorbed_by: "design/tech/elixir.md#building-and-testing"
asked_again: []
cited: [S-0050]
---

# D-0028 The Elixir scripts build the toolchain image only when it is missing or stale, through scripts/ensure-client-elixir-image.sh, so a stalled registry cannot fail a run

`scripts/ensure-client-elixir-image.sh` builds the toolchain image only when it is missing or stale, so a run with a current image needs no registry. S-0021 made it so. S-0050 pinned the case in `scripts/test-ensure-client-elixir-image.sh` and closed I-0003.

A build or pull that is needed can still hang in an unattended session, in Docker Desktop's credential helper. The workaround, an empty `DOCKER_CONFIG` for that command only, is in `design/tech/elixir.md`, under "Building and testing". S-0050 tried it, and the build succeeded; the hang itself was not reproduced.

Sources: I-0002, S-0021, I-0003, S-0050 (`wip/archive/agents/S-0050.md`, Decisions).
