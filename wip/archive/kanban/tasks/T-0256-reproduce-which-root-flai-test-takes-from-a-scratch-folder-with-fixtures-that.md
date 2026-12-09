---
id: T-0256
type: task
nature: research
title: Reproduce which root flai test takes from a scratch folder, with fixtures that run nothing real
status: done
parent: S-0068
owner: alex
created: 2026-12-09T00:40:52Z
updated: 2026-12-09T09:28:55Z
transitions:
  - to: ready
    at: 2026-12-09T09:28:40Z
    by: agent-S-0068
  - to: in-progress
    at: 2026-12-09T09:28:40Z
    by: agent-S-0068
  - to: done
    at: 2026-12-09T09:28:55Z
    by: agent-S-0068
stream: S-0068
tags: [flai, testing]
usage:
  source: log
  seconds: 15
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 1042
      cache_read: 353416
      cache_write: 11219
      cost: 0.0907
---
# T-0256 Reproduce which root flai test takes from a scratch folder, with fixtures that run nothing real

## Work

Show I-0041 on the installed flai without running a real tier. It comes first: the rule states what this shows.

- The story's agent does this task itself. In S-0055 a task sub-agent reported that `git init` was refused to it.
- Make an outer fixture with `git init` and a `system-flow.yaml` whose one tier only echoes. Put it in a folder from `mktemp -d`. Where the session grants no folder outside the project, put it under the worktree's git-ignored `bin/S-0068/`.
- Inside it, make one folder with its own manifest and echoing tier and no `.git`, and a second the same with `git init`.
- In each folder run `git rev-parse --show-toplevel`. Run `flai test --all` only when that prints a fixture's folder, never the story's worktree.
- Planning read system-flow's `flai/cmd/test.go`: git's top level wins, and the nearest `system-flow.yaml` counts only outside git. Confirm it by running.

## Done when

- This task's Notes hold the flai version, the commands, and the tier each folder ran: the folder with no `.git` ran the outer fixture's tier, and the folder with one ran its own.
- No tier of this project ran.
- Or the Notes say that the installed flai no longer takes the outer root. Then no rule is written, and the story's agent follows D-0045.

## Notes

Run on flai 1.115.32 (commit 1d374f768), 2026-12-09, in fixtures under the git-ignored `bin/S-0068/probe/`. Each manifest has one tier that only echoes `RAN-<name>`.

| Folder | Own manifest | Own `.git` | `git rev-parse --show-toplevel` | Tier `flai test --all` ran |
|--------|--------------|------------|----------------------------------|----------------------------|
| `outer` | yes | yes | `outer` | `outer` |
| `outer/nogit` | yes (tier `nogit`) | no | `outer` | `outer` |
| `outer/withgit` | yes (tier `withgit`) | yes | `outer/withgit` | `withgit` |

- The folder with no `.git` ran the enclosing checkout's tier, not its own. The folder with one ran its own. I-0041 holds on this flai.
- The fixture's outer checkout stands in for the story's worktree, so no tier of this project ran. A probe whose top level is the worktree would run the real suite, which this task did not do.
- The commands: `git init` in `outer` and `outer/withgit`, a `system-flow.yaml` in each of the three, then `flai test --all` from each folder, `GIT_CONFIG_GLOBAL=/dev/null`.
- `git init` was not refused here: the fixtures sit under the git-ignored `bin/S-0068/`, which the session grants.
