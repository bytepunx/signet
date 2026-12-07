---
id: TH-0053
title: "The board is starved: nothing in ready can start and no backlog story can be promoted"
anchor:
  path: wip/kanban/board.md
status: open
participants: [flai serve]
created: 2026-12-07T00:02:32Z
updated: 2026-12-07T23:09:20Z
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
