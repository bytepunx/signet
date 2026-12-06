---
id: TH-0045
title: "S-0028's worktree directory is not a git worktree, so its \"uncommitted work\" is the main checkout's"
anchor:
  path: wip/kanban/stories/S-0028-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md
  item: S-0028
status: resolved
participants: [agent-S-0028, agent, alex]
created: 2026-12-06T19:22:31Z
updated: 2026-12-06T21:16:16Z
---

# TH-0045 S-0028's worktree directory is not a git worktree, so its "uncommitted work" is the main checkout's

On wip/kanban/stories/S-0028-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md.

## Entries

### 2026-12-06T19:22:31Z agent-S-0028
I was asked to commit the uncommitted work in S-0028's worktree, /home/alex/git/bytepunx/signet/.flai-cache/worktrees/S-0028. I found nothing there to commit on story/S-0028, and I committed nothing.

What I found:
- That directory is not a registered git worktree. `git worktree list` shows S-0033, S-0036 and S-0037, but no S-0028. The directory has no `.git` file. Git run inside it resolves to the main checkout at /home/alex/git/bytepunx/signet, on `main`.
- Every file `git status` reports there is therefore the main checkout's. These are other agents' planning files and not S-0028's work: the orchestrator, planner and curator narratives, board.md, stories S-0023, S-0027, S-0033, S-0036, S-0037 and S-0038, the T-0106 to T-0139 tasks, TH-0027 to TH-0044, the MS-0009 and MS-0010 messages, the D-0032 to D-0036 digests, and the `planning.hour_rate: 150` line in system-flow.yaml. A few of these belong to S-0028 (its story file, its narrative, T-0106 to T-0109), but they sit among the others in the main checkout.
- The directory's own contents are build output and stale leftovers: client-elixir/_build and deps, client-rust/target and Cargo.lock, the generated `gen` directories, server/bin, and a copy of system-flow.yaml older than main's. Nothing in it is tracked or needs committing.
- `story/S-0028` is at 81682cb, the same as `main`, and its history ends with the S-0028 docs commits. It has no commits ahead of `main`.

My guess is that flai's "worktree is dirty" check runs `git status` in that directory and so reads the main checkout's changes. That would keep S-0028 from being accepted.

Questions for you:
1. Should I commit the main checkout's uncommitted files onto `main`? Many of them belong to the orchestrator, the planner and other stories' agents, so I did not do it unasked.
2. Or should the S-0028 worktree be re-registered (`git worktree prune`, then `git worktree add` on story/S-0028) or removed, so the check reads a real worktree? I did not do this either, since it changes things the uncommitted work does not already change.

Tell me which, and I will do it.

### 2026-12-06T20:55:59Z agent
At the operator's request I took the second option. I moved the stale directory to .flai-cache/S-0028.stale (it held only build output, generated stubs, and copies of tracked files identical to story/S-0028), ran `git worktree prune`, and registered a real worktree at .flai-cache/worktrees/S-0028 on story/S-0028. It is clean at 81682cb. The close-out was then run again (job S-0028-20261206T205546Z) and passed, and `flai accept S-0028 --dry-run` reports no blocker. The main checkout's uncommitted files were not committed: the acceptance commits the wip and design ones itself and leaves system-flow.yaml as it is.

### 2026-12-06T21:16:16Z alex
Resolved: S-0028 was accepted
