---
id: TH-0027
title: "The board is starved: nothing in ready can start and no backlog story can be promoted"
anchor:
  path: wip/kanban/board.md
status: resolved
participants: [flai serve]
created: 2026-11-11T18:33:14Z
updated: 2026-12-06T08:46:29Z
---

# TH-0027 The board is starved: nothing in ready can start and no backlog story can be promoted

On wip/kanban/board.md.

## Entries

### 2026-11-11T18:33:14Z flai serve
No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle. flai serve adds an entry here when the list below changes, and resolves this thread once a story can start.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0022 flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted: a draft; finalize it.
- S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out: a draft; finalize it.
- S-0024 flai check finds `roles.baseline` outside the story at close-out: a draft; finalize it.
- S-0025 flai check finds `roles.definition` outside the story at close-out: a draft; finalize it.
- S-0026 item_new refuses an epic given touches with unrelated doc.topic findings: a draft; finalize it.
- S-0027 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set: a draft; finalize it.
- S-0028 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit: a draft; finalize it.
- S-0030 flai check finds `item.blocked-closed` outside the story at close-out: a draft; finalize it.
- S-0033 flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran: a draft; finalize it.
- S-0034 Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile: a draft; finalize it.

### 2026-11-29T08:13:01Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0022 flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted: a draft; finalize it.
- S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out: a draft; finalize it.
- S-0024 flai check finds `roles.baseline` outside the story at close-out: a draft; finalize it.
- S-0025 flai check finds `roles.definition` outside the story at close-out: a draft; finalize it.
- S-0026 item_new refuses an epic given touches with unrelated doc.topic findings: a draft; finalize it.
- S-0027 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set: a draft; finalize it.
- S-0028 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit: a draft; finalize it.
- S-0030 flai check finds `item.blocked-closed` outside the story at close-out: a draft; finalize it.
- S-0033 flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran: a draft; finalize it.
- S-0034 Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile: a draft; finalize it.
- S-0036 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves: a draft; finalize it.

### 2026-11-29T13:33:56Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0022 flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted: a draft; finalize it.
- S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out: a draft; finalize it.
- S-0024 flai check finds `roles.baseline` outside the story at close-out: a draft; finalize it.
- S-0025 flai check finds `roles.definition` outside the story at close-out: a draft; finalize it.
- S-0026 item_new refuses an epic given touches with unrelated doc.topic findings: a draft; finalize it.
- S-0027 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set: a draft; finalize it.
- S-0028 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit: a draft; finalize it. It waits on TH-0028 Plan for S-0028: four tasks in three layers, and planning.hour_rate needed for the cost of delay.
- S-0030 flai check finds `item.blocked-closed` outside the story at close-out: a draft; finalize it.
- S-0033 flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran: a draft; finalize it.
- S-0034 Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile: a draft; finalize it.
- S-0036 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves: a draft; finalize it.

### 2026-11-29T13:49:31Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0022 flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted: a draft; finalize it.
- S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out: a draft; finalize it.
- S-0024 flai check finds `roles.baseline` outside the story at close-out: a draft; finalize it.
- S-0025 flai check finds `roles.definition` outside the story at close-out: a draft; finalize it.
- S-0026 item_new refuses an epic given touches with unrelated doc.topic findings: a draft; finalize it.
- S-0027 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set: a draft; finalize it.
- S-0028 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit: a draft; finalize it. It waits on TH-0028 Plan for S-0028: four tasks in three layers, and planning.hour_rate needed for the cost of delay.
- S-0030 flai check finds `item.blocked-closed` outside the story at close-out: a draft; finalize it.
- S-0033 flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran: a draft; finalize it. It waits on TH-0029 Plan for S-0033: four tasks in three layers, and one limit of the proposed guard.
- S-0034 Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile: a draft; finalize it.
- S-0036 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves: a draft; finalize it. It waits on TH-0030 Plan for S-0036: six tasks in two layers, with Python and C# added to the fix.

### 2026-12-06T08:21:18Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0022 flai verify panics with a nil pointer dereference at verify.go:244 when its test tier is interrupted: a draft; finalize it.
- S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out: a draft; finalize it.
- S-0024 flai check finds `roles.baseline` outside the story at close-out: a draft; finalize it.
- S-0025 flai check finds `roles.definition` outside the story at close-out: a draft; finalize it.
- S-0026 item_new refuses an epic given touches with unrelated doc.topic findings: a draft; finalize it.
- S-0027 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set: a draft; finalize it.
- S-0028 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit: a draft; finalize it. It waits on TH-0028 Plan for S-0028: four tasks in three layers, and planning.hour_rate needed for the cost of delay.
- S-0030 flai check finds `item.blocked-closed` outside the story at close-out: a draft; finalize it.
- S-0033 flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran: a draft; finalize it. It waits on TH-0029 Plan for S-0033: four tasks in three layers, and one limit of the proposed guard.
- S-0034 Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile: a draft; finalize it.
- S-0036 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves: a draft; finalize it. It waits on TH-0030 Plan for S-0036: six tasks in two layers, with Python and C# added to the fix.
- S-0037 signet bundle push sends plain config with --config-path: a draft; finalize it.

### 2026-12-06T08:46:29Z flai serve
Resolved: Every in-progress lane is taken, so the board is no longer starved.
