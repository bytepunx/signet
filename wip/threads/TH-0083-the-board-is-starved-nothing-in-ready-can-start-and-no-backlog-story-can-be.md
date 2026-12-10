---
id: TH-0083
title: "The board is starved: nothing in ready can start and no backlog story can be promoted"
anchor:
  path: wip/kanban/board.md
status: open
participants: [flai serve]
created: 2026-12-08T03:28:33Z
updated: 2026-12-10T22:09:48Z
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

### 2026-12-09T00:41:04Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0067 A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed: a draft; finalize it.
- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0069 Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock: a draft; finalize it. It waits on TH-0089 Plan of S-0069: a client-only fix in two tasks; one cost of delay input needed.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0071 The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry: a draft; finalize it.
- S-0072 The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry: a draft; finalize it.
- S-0073 The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired: a draft; finalize it.
- S-0074 A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry: a draft; finalize it.

### 2026-12-09T00:56:37Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0069 Cancelling the Rust client's wait_for_restart has no effect while it waits for the restart lock: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0071 The Python client fixes the SVID at dial, so its channel stops working when signet closes the connection at that SVID's expiry: a draft; finalize it. It waits on TH-0091 Plan of S-0071: rotate the Python channel with each SVID, four tasks in three layers, one cost of delay input.
- S-0072 The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry: a draft; finalize it.
- S-0073 The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired: a draft; finalize it. It waits on TH-0094 Plan of S-0073: eight tasks after S-0071 and S-0072; a cost of delay input and a route for Python needed.
- S-0074 A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry: a draft; finalize it. It waits on TH-0095 Plan of S-0074: send a bundle revision when a watch opens; ten tasks in four layers; one cost of delay input.

### 2026-12-09T01:19:49Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 1 in-progress lane stands idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.

### 2026-12-09T04:24:13Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0075 Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI: a draft; finalize it.

### 2026-12-09T04:39:36Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0075 Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI: a draft; finalize it. It waits on TH-0097 Plan for S-0075: a TLS bridge for Python's dial_workload; the fix and the cost of delay inputs need your answer.
- S-0076 mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record: a draft; finalize it.

### 2026-12-09T04:54:47Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0076 mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record: a draft; finalize it. It waits on TH-0100 Plan of S-0076: upgrade grpc, gun, and cowlib in three tasks; a cost of delay input needed, and S-0078 duplicates this story.
- S-0077 A bundle change made between a service's first fetch and the first open of its watch is never reported: a draft; finalize it.
- S-0078 The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record: a draft; finalize it. It waits on TH-0098 Plan for S-0078: upgrade the locked cowlib, grpc, and grpc_core; S-0076 duplicates it; cost of delay inputs needed.
- S-0079 wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade: a draft; finalize it.

### 2026-12-09T05:16:30Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0077 A bundle change made between a service's first fetch and the first open of its watch is never reported: a draft; finalize it.
- S-0078 The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record: a draft; finalize it. It waits on TH-0098 Plan for S-0078: upgrade the locked cowlib, grpc, and grpc_core; S-0076 duplicates it; cost of delay inputs needed.
- S-0079 wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade: a draft; finalize it.

### 2026-12-09T05:31:41Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 1 in-progress lane stands idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0079 wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade: a draft; finalize it.

### 2026-12-09T06:12:07Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0068 A flai test probe in a scratch folder under a worktree runs the real suite, because flai takes the worktree as its root: a draft; finalize it.
- S-0070 flai guard refuses a task sub-agent read-only git commands such as for-each-ref and check-ignore: a draft; finalize it.
- S-0079 wait_for_events ends a story's agent while its close-out and kluster deploy are held for a flai serve upgrade: a draft; finalize it.
- S-0080 The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host: a draft; finalize it.

### 2026-12-09T09:29:59Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 1 in-progress lane stands idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-09T18:06:23Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0081 flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running: a draft; finalize it.

### 2026-12-09T18:22:06Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0081 flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running: a draft; finalize it.
- S-0082 Each send-back from review appends a line to the end of the story file's Notes, which conflicts with the agent's own Notes text at the next acceptance rebase: a draft; finalize it.

### 2026-12-09T18:37:18Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-10T20:36:43Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0083 A commit on a story's branch after its move to review leaves the review's state job waiting for a deploy at the old head, and stream sync refused: a draft; finalize it.

### 2026-12-10T20:52:13Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0084 The Rust client's wait_for_restart leaves its bundle watch running after it returns the lock: a draft; finalize it.

### 2026-12-10T21:39:18Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 3 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.

### 2026-12-10T21:54:23Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 4 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

Each backlog story, in the pull order, and the decision it waits on:

- S-0086 The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times: a draft; finalize it. It waits on TH-0120 Plan of S-0086: end the Rust stream on either clock, two tasks in two layers.
- S-0087 The Go, TypeScript, and C# clients' wait for restart leaves its bundle watch running after it returns: a draft; finalize it.

### 2026-12-10T22:09:48Z flai serve
The list changed. No story in ready can start, no backlog story can be promoted, and 2 in-progress lanes stand idle.

This host has no reminder channel, so without one nothing reminds you of this thread off the dashboard. Set one in a shell on the host with `flai serve notify set --url <webhook>` or `flai serve notify set --command <command>`.

The backlog holds no story that is not in ready: write or plan one to start work again.
