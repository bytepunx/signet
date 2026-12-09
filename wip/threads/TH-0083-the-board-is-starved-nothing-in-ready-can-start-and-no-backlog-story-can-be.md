---
id: TH-0083
title: "The board is starved: nothing in ready can start and no backlog story can be promoted"
anchor:
  path: wip/kanban/board.md
status: open
participants: [flai serve]
created: 2026-12-08T03:28:33Z
updated: 2026-12-09T00:26:04Z
---

# TH-0083 The board is starved: nothing in ready can start and no backlog story can be promoted

On wip/kanban/board.md.

## Entries

### 2026-12-08T03:28:33Z flai serve
No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle. flai serve adds an entry here when the list below changes, at most once every 15 minutes, and resolves this thread once a story has been able to start, or be promoted, for 15 minutes.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges: a draft; finalize it. It waits on TH-0076 Plan of S-0052: document the kluster block limit, three tasks in three layers, one question on the solution.
- S-0053 flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority): a draft; finalize it. It waits on TH-0079 Plan of S-0053: the deploy names the stale kubeconfig and its remedy; criterion 1 asks for more than signet can do.
- S-0058 flai creates an epic with touches that flai edit then refuses to change or clear: a draft; finalize it. It waits on TH-0075 Plan of S-0058: the fix belongs to flai, so two tasks verify and close after a release; one cost of delay input.

### 2026-12-08T03:46:28Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0052 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges: a draft; finalize it. It waits on TH-0076 Plan of S-0052: document the kluster block limit, three tasks in three layers, one question on the solution.
- S-0053 flai serve's kluster deploy fails at the namespace step: kubectl cannot verify the cluster API certificate (x509: signed by unknown authority): a draft; finalize it. It waits on TH-0079 Plan of S-0053: the deploy names the stale kubeconfig and its remedy; criterion 1 asks for more than signet can do.
- S-0058 flai creates an epic with touches that flai edit then refuses to change or clear: a draft; finalize it. It waits on TH-0075 Plan of S-0058: the fix belongs to flai, so two tasks verify and close after a release; one cost of delay input.
- S-0064 Stories that add a project rule append to the same place in work-management.md, so those in progress together conflict: a draft; finalize it.

### 2026-12-08T04:01:31Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 1 in-progress lane stands idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-08T05:28:58Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0065 A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing: a draft; finalize it.

### 2026-12-08T05:44:46Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-09T00:10:44Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0066 Nothing checks a story's kluster namespace before acceptance, because signet's manifest names no checks: held (no-touches): declares no touches, so it may change what S-0053 (in progress) and S-0064 (in progress) change; starts when it declares touches that overlap no story's in progress, or when S-0053 and S-0064 move to review, are cancelled, or are sent back; no forecast duration; no cost of delay value.

### 2026-12-09T00:26:04Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.
