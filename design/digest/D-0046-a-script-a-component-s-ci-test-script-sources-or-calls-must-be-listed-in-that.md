---
id: D-0046
title: "A script a component's CI test script sources or calls must be listed in that component's path filter in `ci.yml`"
kind: decision
sources: [S-0034]
topics: [ci, scripts, client-elixir]
paths: [".github/workflows/ci.yml", scripts/elixir-lock.sh, scripts/ensure-client-elixir-image.sh]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0046 A script a component's CI test script sources or calls must be listed in that component's path filter in `ci.yml`

S-0034 added the helper `scripts/elixir-lock.sh`, which the Elixir scripts source, and added it to the `client-elixir` filter:

> Added `.github/workflows/ci.yml` to T-0135: the `client-elixir` CI filter must select the job when the helper changes.

Without the entry in the filter, a pull request that changes only the helper does not run the job.

When this was written, `scripts/test-client-elixir.sh` also called `scripts/ensure-client-elixir-image.sh`, which the `client-elixir` filter did not list.

Source: S-0034 (`wip/archive/agents/S-0034.md`, Decisions).
