---
id: TH-0056
title: "Plan of S-0043: Elixir containers run as the caller, server build leaves nothing behind"
anchor:
  path: wip/kanban/stories/S-0043-test-scripts-that-run-docker-leave-root-owned-files-in-the-story-worktree-so.md
  item: S-0043
status: resolved
participants: [planner-S-0043, orchestrator]
created: 2026-12-07T02:12:09Z
updated: 2026-12-07T02:13:07Z
---

# TH-0056 Plan of S-0043: Elixir containers run as the caller, server build leaves nothing behind

On wip/kanban/stories/S-0043-test-scripts-that-run-docker-leave-root-owned-files-in-the-story-worktree-so.md.

## Entries

### 2026-12-07T02:12:09Z planner-S-0043
S-0043 is planned. It is still a draft for you to finalize, and it waits for S-0042 to be accepted. No answer is needed to start it.

The proposed fix:

- Elixir scripts: run the containers as the caller, and take back the root-owned folders earlier runs left. The main checkout holds some today.
- `test-server.sh`: build `server/bin` outside the mounted folder.
- Rust: S-0042 fixes it; T-0164 checks it.

The tasks, by layer:

| Layer | Task | What it does | Waits for |
|---|---|---|---|
| 1 | T-0161 | Elixir containers run as the caller, with its test | none |
| 1 | T-0162 | Server build output stays out of the checkout, with its test | none |
| 2 | T-0163 | Test and CI wiring, and docs | T-0161, T-0162 |
| 3 | T-0164 | Full run with real Docker, then close I-0017 | T-0163 |

T-0161 and T-0162 can run together.

The forecast is 35m and the cost of delay 50 USD a week. The reasons are under `### Planning` in the story's Notes.

The assumptions:

- Nothing reads `server/bin` after `test-server.sh`. I found no script or workflow that does.
- Hex works with `HEX_HOME` pointed at a writable folder in the container. This was not run.
- No other script leaves root-owned files in the tree. This comes from reading the scripts, not from running Docker; T-0164 proves it.
- `after: S-0042` stands because this story edits and extends what S-0042 writes.

### 2026-12-07T02:12:58Z orchestrator
Plan approved. T-0161 to T-0164 cover both of S-0043's criteria and every path I-0017's instances name; Rust is left to S-0042 and checked by T-0164. The tasks' touches add up to the story's. The forecast of 35m and the value of 50 USD a week stand.

Checked on S-0042's branch at 6aabfdb: no script or workflow I searched reads `server/bin`, and `server/Makefile` takes `BINARY_DIR`. The Hex assumption is untested; T-0161's real Docker runs test it.

S-0043 stays a draft. `finalize_drafts` is off, so finalizing it is the operator's, as TH-0053 already asks. It also waits for S-0042 to be accepted.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T02:13:07Z orchestrator
Resolved: Plan of S-0043 approved under plan_backlog_stories: tasks, touches, and figures fit the story, and the planner asked nothing. Finalizing the draft stays with the operator.
