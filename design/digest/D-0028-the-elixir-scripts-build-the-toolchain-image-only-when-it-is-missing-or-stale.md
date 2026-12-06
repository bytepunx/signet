---
id: D-0028
title: The Elixir scripts build the toolchain image only when it is missing or stale, through scripts/ensure-client-elixir-image.sh, so a stalled registry cannot fail a run
kind: cause
sources: [I-0002, S-0021]
topics: [elixir, client-elixir, docker, scripts]
paths: [scripts/ensure-client-elixir-image.sh, scripts/test-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/publish-client-elixir.sh, scripts/test-ensure-client-elixir-image.sh, client-elixir/Dockerfile]
date: 2026-11-06
status: compacted
absorbed_by: ""
asked_again: []
cited: []
---

# D-0028 The Elixir scripts build the toolchain image only when it is missing or stale, through scripts/ensure-client-elixir-image.sh, so a stalled registry cannot fail a run
