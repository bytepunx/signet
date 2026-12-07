---
id: I-0017
title: Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied
class: defect
status: closed
count: 2
cost: 12m
first_reported: 2026-11-09T05:50:12Z
last_reported: 2026-12-07T01:57:31Z
updated: 2026-12-07T19:23:02Z
---

# I-0017 Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied

## Description
Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied

## Instances

### 2026-11-09T05:50:12Z
Accepting S-0035 merged the branch, then 'git worktree remove .flai-cache/worktrees/S-0035' failed: 'Permission denied', and the acceptance stopped before move, archive, and commit. The worktree held 1246 root-owned paths: client-elixir/deps, client-elixir/_build, client-elixir/lib/gen, client-rust/target, client-rust/Cargo.lock, server/bin, written by the containers scripts/test-client-elixir.sh, test-client-rust.sh, and test-server.sh run without --user. Cleared with 'docker run --rm -v <worktree>:/w alpine chown -R <uid>:<gid> /w', then rm -rf and git worktree prune, then flai accept again, which completed. Fix: run the test containers as the caller (--user $(id -u):$(id -g), as test-client-csharp.sh does after S-0031), or chown the bind mounts at the end of each script.

### 2026-12-07T01:57:31Z
Story: S-0042.
The Elixir test, integration, and publish scripts and the server build left root-owned `client-elixir/deps`, `client-elixir/_build`, `client-elixir/lib/gen`, and `server/bin` in the worktree, which the agent removed through a container before review. S-0042 stopped the Rust test script leaving a root-owned `client-rust/target`; the others remain.

## Impact
Every acceptance of a story whose close-out ran the Docker-based test tiers hits this until the scripts stop writing as root.

- time_lost_per_cycle: 20m

## Remediation

Story S-0043 remediates this issue, created from it at 2026-12-07T01:57:47Z.
Closed 2026-12-07T19:23:02Z: S-0043 stopped the remaining writes as root. The Elixir test, integration, and publish scripts run their containers as the caller (scripts/elixir-container.sh) and give back folders earlier root runs left, which covers client-elixir/deps, _build, and lib/gen. scripts/test-server.sh builds into /tmp/bin of its container, so no server/bin is written. client-rust/target was fixed by S-0042, and client-rust/Cargo.lock is created by the caller before cargo runs. test-client-elixir-mounts.sh and test-server-mounts.sh reproduce the cause. After scripts/test.sh, scripts/integration.sh, and the Elixir publish dry run with real Docker, nothing in the worktree belonged to another user.
