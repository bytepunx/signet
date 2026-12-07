---
id: D-0046
title: "A script a component's CI test script sources or calls must be listed in that component's path filter in `ci.yml`"
kind: decision
sources: [S-0034, S-0043]
topics: [ci, scripts, client-elixir]
paths: [".github/workflows/ci.yml", scripts/elixir-lock.sh, scripts/ensure-client-elixir-image.sh, scripts/elixir-container.sh]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0043]
---

# D-0046 A script a component's CI test script sources or calls must be listed in that component's path filter in `ci.yml`

S-0034 added the helper `scripts/elixir-lock.sh`, which the Elixir scripts source, and added it to the `client-elixir` filter:

> Added `.github/workflows/ci.yml` to T-0135: the `client-elixir` CI filter must select the job when the helper changes.

Without the entry in the filter, a pull request that changes only the helper does not run the job. S-0043 added its helper, `scripts/elixir-container.sh`, to the same filter.

One gap remains. `scripts/elixir-container.sh` calls `scripts/ensure-client-elixir-image.sh`, which the filter does not list. S-0043 saw it and left it:

> scripts/ensure-client-elixir-image.sh stays out of the client-elixir CI path filter (D-0046): a gap older than this story.

Sources: S-0034 (`wip/archive/agents/S-0034.md`, Decisions), S-0043 (`wip/archive/agents/S-0043.md`, Decisions).
