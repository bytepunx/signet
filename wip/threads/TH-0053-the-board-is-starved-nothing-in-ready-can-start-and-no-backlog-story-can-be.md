---
id: TH-0053
title: "The board is starved: nothing in ready can start and no backlog story can be promoted"
anchor:
  path: wip/kanban/board.md
status: resolved
participants: [flai serve]
created: 2026-12-07T00:02:32Z
updated: 2026-12-08T03:00:25Z
---

# TH-0053 The board is starved: nothing in ready can start and no backlog story can be promoted

On wip/kanban/board.md.

## Entries

### 2026-12-07T00:02:32Z flai serve
No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle. flai serve adds an entry here when the list below changes, at most once every 15 minutes, and resolves this thread once a story has been able to start, or be promoted, for 15 minutes.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-07T01:35:33Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0042 Client releases from the S-0041 acceptance failed to publish: rust, csharp, elixir, python, and typescript reached no registry, so signet-client 0.7.1's acquire_lock fix is not on crates.io: no forecast duration; no cost of delay value.

### 2026-12-07T01:50:59Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-07T02:06:57Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0043 Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied: a draft; finalize it.

### 2026-12-07T04:40:08Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0043 Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied: held by `after`; the root of its chain is S-0042 Client releases from the S-0041 acceptance failed to publish: rust, csharp, elixir, python, and typescript reached no registry, so signet-client 0.7.1's acquire_lock fix is not on crates.io (review).

### 2026-12-07T04:55:45Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0044 The TypeScript client's dialWorkload fetches one SVID per dial and never rotates it, so a long-lived channel fails with bad certificate once the SVID expires: held by `after`; the root of its chain is S-0042 Client releases from the S-0041 acceptance failed to publish: rust, csharp, elixir, python, and typescript reached no registry, so signet-client 0.7.1's acquire_lock fix is not on crates.io (review).

### 2026-12-07T19:13:07Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0045 The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run: a draft; finalize it.

### 2026-12-07T19:57:11Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-07T20:18:41Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0046 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later: a draft; finalize it.

### 2026-12-07T20:34:40Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0046 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later: a draft; finalize it. It waits on TH-0062 Plan of S-0046: the lint skips flai's issue files, two tasks in two layers, one cost of delay input.

### 2026-12-07T21:21:23Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0046 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later: a draft; finalize it. It waits on TH-0062 Plan of S-0046: the lint skips flai's issue files, two tasks in two layers, one cost of delay input.
- S-0047 npm serves a TypeScript client with SVID rotation, since every release after 0.9.0 failed at the upload: a draft; finalize it.

### 2026-12-07T21:37:18Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0046 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later: a draft; finalize it. It waits on TH-0062 Plan of S-0046: the lint skips flai's issue files, two tasks in two layers, one cost of delay input.
- S-0048 flai test runs the whole suite for a markdown-only change, because the manifest declares no tests: a draft; finalize it.

### 2026-12-07T21:52:38Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 1 in-progress lane stands idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0046 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later: a draft; finalize it. It waits on TH-0062 Plan of S-0046: the lint skips flai's issue files, two tasks in two layers, one cost of delay input.

### 2026-12-07T23:09:20Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-07T23:52:33Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0050 scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally: a draft; finalize it.
- S-0051 smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository: a draft; finalize it.
- S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges: a draft; finalize it.

### 2026-12-08T00:07:43Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0050 scripts/test-client-elixir.sh stalls in docker build when the registry is unreachable although the toolchain image exists locally: a draft; finalize it.
- S-0051 smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository: a draft; finalize it.
- S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges: a draft; finalize it. It waits on TH-0076 Plan of S-0052: document the kluster block limit, three tasks in three layers, one question on the solution.
- S-0053 flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority): a draft; finalize it. It waits on TH-0079 Plan of S-0053: the deploy names the stale kubeconfig and its remedy; criterion 1 asks for more than signet can do.
- S-0054 The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace: a draft; finalize it. It waits on TH-0070 Plan of S-0054: the kluster deploy allowlists the namespace's signet-admin, three tasks in three layers.
- S-0055 The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause: a draft; finalize it.
- S-0056 The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume: a draft; finalize it.
- S-0057 Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream: a draft; finalize it.
- S-0058 flai creates an epic with touches that flai edit then refuses to change or clear: a draft; finalize it. It waits on TH-0075 Plan of S-0058: the fix belongs to flai, so two tasks verify and close after a release; one cost of delay input.
- S-0059 A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one: a draft; finalize it.
- S-0060 flai check finds `roles.definition` outside the story at close-out: a draft; finalize it.
- S-0061 flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch: a draft; finalize it.
- S-0062 A story whose criteria need a publish can never be accepted, because publishing tags only accepted work: a draft; finalize it.
- S-0063 signet's server keeps serving a workload connection after the client certificate on it has expired: a draft; finalize it. It waits on TH-0081 Plan of S-0063: close a workload connection at the client certificate's expiry, four tasks in two layers, one cost of delay input.

### 2026-12-08T01:18:49Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges: a draft; finalize it. It waits on TH-0076 Plan of S-0052: document the kluster block limit, three tasks in three layers, one question on the solution.
- S-0053 flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority): a draft; finalize it. It waits on TH-0079 Plan of S-0053: the deploy names the stale kubeconfig and its remedy; criterion 1 asks for more than signet can do.
- S-0054 The kluster deploy grants signet-admin no admin permission, so a story cannot try an admin command against its namespace: a draft; finalize it. It waits on TH-0070 Plan of S-0054: the kluster deploy allowlists the namespace's signet-admin, three tasks in three layers.
- S-0055 The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause: a draft; finalize it.
- S-0056 The Rust test tier can test another worktree's build, because every worktree shares one cargo target volume: a draft; finalize it.
- S-0057 Cancelling the Rust client's watch_bundle has no effect until the first change, because it does not watch cancel while opening the stream: a draft; finalize it.
- S-0058 flai creates an epic with touches that flai edit then refuses to change or clear: a draft; finalize it. It waits on TH-0075 Plan of S-0058: the fix belongs to flai, so two tasks verify and close after a release; one cost of delay input.
- S-0059 A story with nothing to deploy takes one of the two kluster agent namespaces, so a story with code to check is refused one: a draft; finalize it.
- S-0060 flai check finds `roles.definition` outside the story at close-out: a draft; finalize it.
- S-0061 flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch: a draft; finalize it.
- S-0062 A story whose criteria need a publish can never be accepted, because publishing tags only accepted work: a draft; finalize it.
- S-0063 signet's server keeps serving a workload connection after the client certificate on it has expired: a draft; finalize it. It waits on TH-0081 Plan of S-0063: close a workload connection at the client certificate's expiry, four tasks in two layers, one cost of delay input.

### 2026-12-08T03:00:25Z flai serve
Resolved: S-0061 flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch in ready can start, so the board is no longer starved.
