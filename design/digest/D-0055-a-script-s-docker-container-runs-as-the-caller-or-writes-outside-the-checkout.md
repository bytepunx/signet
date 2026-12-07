---
id: D-0055
title: "A script's Docker container runs as the caller or writes outside the checkout, because a root-owned file in a worktree stops `flai accept` removing it"
kind: cause
sources: [I-0017, S-0043]
topics: [scripts, testing, docker]
paths: [scripts/elixir-container.sh, scripts/test-server.sh, scripts/test-client-rust.sh, scripts/test-client-elixir-mounts.sh, scripts/test-server-mounts.sh]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0055 A script's Docker container runs as the caller or writes outside the checkout, because a root-owned file in a worktree stops `flai accept` removing it

Accepting S-0035 merged the branch, then `git worktree remove` failed with `Permission denied`, and the acceptance stopped before the move, archive, and commit (I-0017). The containers that ran without `--user` had written root-owned files into the worktree.

S-0043 closed the issue with a way per script:

> The Elixir test, integration, and publish scripts run their containers as the caller (scripts/elixir-container.sh) and give back folders earlier root runs left […]. scripts/test-server.sh builds into /tmp/bin of its container, so no server/bin is written. client-rust/target was fixed by S-0042, and client-rust/Cargo.lock is created by the caller before cargo runs.

A volume mounted inside a component folder also leaves a root-owned folder there, so the Rust build output lives in a volume outside the mount. `scripts/test-client-elixir-mounts.sh` and `scripts/test-server-mounts.sh` test this against a fake `docker`.

Sources: I-0017 (Instances and Remediation), S-0043.
