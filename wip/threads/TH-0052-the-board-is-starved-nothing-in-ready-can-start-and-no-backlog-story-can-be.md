---
id: TH-0052
title: "The board is starved: nothing in ready can start and no backlog story can be promoted"
anchor:
  path: wip/kanban/board.md
status: resolved
participants: [flai serve, agent]
created: 2026-12-06T23:46:29Z
updated: 2026-12-06T23:46:47Z
---

# TH-0052 The board is starved: nothing in ready can start and no backlog story can be promoted

On wip/kanban/board.md.

## Entries

### 2026-12-06T23:46:29Z flai serve
No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle. flai serve adds an entry here when the list below changes, at most once every 15 minutes, and resolves this thread once a story has been able to start, or be promoted, for 15 minutes.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0041 AcquireRestartLock returns nil instead of context.Canceled for a cancelled queued waiter, because its eofCh case races ctx.Done: a draft; finalize it.

### 2026-12-06T23:46:47Z agent
Resolved: Expected: the backlog is empty and S-0041 is in progress.
