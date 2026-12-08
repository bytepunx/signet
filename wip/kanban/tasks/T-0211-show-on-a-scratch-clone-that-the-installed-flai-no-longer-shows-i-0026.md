---
id: T-0211
type: task
nature: remediation
title: Show on a scratch clone that the installed flai no longer shows I-0026
status: backlog
parent: S-0058
owner: alex
created: 2026-12-07T23:55:13Z
updated: 2026-12-07T23:55:13Z
transitions: []
stream: S-0058
tags: [flai]
---
# T-0211 Show on a scratch clone that the installed flai no longer shows I-0026

## Work

First layer: it waits for no task.

1. Read `flai version`. Find in system-flow the commit that fixes I-0026, the first release that holds it, and its test. flai 1.115.15 has the defect.
2. If no installed release holds the fix, change nothing: block this task with `flai block`, ask on a thread on S-0058, and close nothing.
3. On a scratch clone under the worktree's git-ignored `bin/S-0058/`, never on the real board, run the calls I-0026 names: `flai epic new --touches`, the MCP `item_new` for an epic with touches, and `flai edit --touches` to change and to clear them.
4. Write each call and its result in this task's Notes, then remove the clone.

No signet test fits: no tier here covers flai (D-0045). Where system-flow has a test for the fix, that test is the proof.

## Done when

- This task's Notes hold the flai version, the fixing commit, and each call with its result.
- No epic can be left holding touches that flai refuses to change or clear.
- The scratch clone is gone.

## Notes
