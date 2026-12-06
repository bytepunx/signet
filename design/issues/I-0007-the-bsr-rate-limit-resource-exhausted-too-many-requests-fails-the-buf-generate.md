---
id: I-0007
title: "The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out"
class: blocker
status: closed
count: 5
cost: 19m
first_reported: 2026-10-29T18:07:14Z
last_reported: 2026-11-08T00:40:55Z
updated: 2026-12-06T22:26:10Z
---

# I-0007 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out

## Description
The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out

## Instances

### 2026-10-29T18:07:14Z
Story: S-0010.
S-0010 close-out: test-client-csharp.sh, then five components, failed in buf generate with BSR resource_exhausted; a workflow-only change selects every component tier

### 2026-10-29T18:24:29Z
Story: S-0010.
Retried the close-out four times over about 30 minutes; every run failed in buf generate with resource_exhausted. BUF_TOKEN is unset in the agent environment.

### 2026-11-06T07:30:28Z
Story: S-0031.
S-0031: two close-outs stopped at the test tier on resource_exhausted from buf generate (client-csharp, client-rust, then server and clients)

### 2026-11-06T07:37:40Z
Story: S-0029.
S-0029: the close-out stopped at the test tier at f2b2e47 (job S-0029-20261106T073646Z, 40s) on a docs-only change. test.sh failed server, client-go, client-python, client-typescript, client-rust and client-csharp; client-elixir passed. Running scripts/test-client-go.sh in the worktree shows `Failure: resource_exhausted: too many requests` from buf generate. The same cause as S-0031's TH-0021. The change is not the cause.

### 2026-11-08T00:40:55Z
Story: S-0035.
S-0035: the close-out stopped at the test tier. Five client components (client-go, client-python, client-typescript, client-rust, client-csharp) failed in buf generate with resource_exhausted: too many requests, and client-elixir had one failing test (lock_test.exs:133). The story changes only scripts/, system-flow.yaml, and docs/operators. BUF_TOKEN is unset in the agent environment.

## Remediation

Story S-0023 remediates this issue, created from it at 2026-11-05T19:24:45Z.
Closed 2026-12-06T22:26:10Z: S-0023: scripts/buf-generate.sh retries the BSR rate limit and serves an unchanged schema, template, and arguments from a cache the worktrees share, so a close-out reaches the BSR only after a schema or template change. The last failure says how to set BUF_TOKEN. The test is scripts/test-buf-generate.sh. Fix in the commit "fix: [S-0023] cache generated stubs and retry the BSR rate limit". A cold cache still needs the BSR; the operator sets BUF_TOKEN for flai serve on the host (TH-0039).
