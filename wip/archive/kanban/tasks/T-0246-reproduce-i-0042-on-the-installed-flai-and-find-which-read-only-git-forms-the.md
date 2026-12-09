---
id: T-0246
type: task
nature: research
title: Reproduce I-0042 on the installed flai and find which read-only git forms the guard passes
status: done
parent: S-0070
owner: alex
created: 2026-12-09T00:40:40Z
updated: 2026-12-09T09:29:06Z
transitions:
  - to: ready
    at: 2026-12-09T09:29:03Z
    by: agent-S-0070
  - to: in-progress
    at: 2026-12-09T09:29:03Z
    by: agent-S-0070
  - to: done
    at: 2026-12-09T09:29:06Z
    by: agent-S-0070
stream: S-0070
tags: [flai, guard]
usage:
  source: log
  seconds: 3
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 289
      cache_read: 104497
      cache_write: 3378
      cost: 0.0269
---
# T-0246 Reproduce I-0042 on the installed flai and find which read-only git forms the guard passes

## Work

This task waits for none. It settles whether I-0042 still occurs and which forms the next task's rule may name. It is also the reproduction criterion 1 asks for: the behaviour is flai's, and no test tier here covers flai (D-0045).

The story's agent works this task itself: `flai guard` refuses a sub-agent the command `flai guard`.

1. Note the installed version with `flai version`.
2. For each command below, feed `flai guard` a `PreToolUse` hook input that carries an `agent_id`, a `tool_name` of `Bash`, and the command in `tool_input.command`. Record the exit code, and the refusal text, which I-0042 did not capture.
   - The refused pair: `git for-each-ref` and `git check-ignore <path>`.
   - In place of the first: `git branch --list`, `git branch -r`, and `git tag --list`, each also with a quoted `--format`.
   - In place of the second: `git ls-files --others --ignored --exclude-standard -- <path>` and `git status --porcelain --ignored -- <path>`.
3. Check that each form that passes answers what the refused command would. Use an ignored file under the worktree's git-ignored `bin/S-0070/`, and one that is not ignored, then remove them. Note what no form answers, such as a path that does not exist, or which pattern ignores a path.

If the guard passes the refused pair, flai has fixed the defect. Cancel the task that writes the rule, and close I-0042 naming the release, as D-0045 does.

## Done when

- This task's `## Notes` hold the flai version, each command's exit code, and the refusal text.
- They say which forms stand in for each refused command, and where those fall short.
- Nothing is left under `bin/S-0070/`.

## Notes

Probed on flai 1.115.32 (commit 1d374f768) with a `PreToolUse` input carrying `agent_id`, `tool_name` `Bash`, and the command.

| Command | Exit | Refusal text |
|---------|------|--------------|
| `git for-each-ref` | 2 | a sub-agent (unnamed) cannot run "git for-each-ref": git commands that change the worktree, the index, branches, or history are the story's agent's (ADR-0060). Put what you need done in your final message; the story's agent does it. |
| `git check-ignore bin/S-0070/ign.txt` | 2 | the same text, naming the command |
| `git branch --list` | 0 | |
| `git branch -r` | 0 | |
| `git tag --list` | 0 | |
| `git branch --list --format='%(refname:short)'` | 0 | |
| `git tag --list --format='%(refname:short)'` | 0 | |
| `git ls-files --others --ignored --exclude-standard -- <path>` | 0 | |
| `git status --porcelain --ignored -- <path>` | 0 | |

I-0042 still occurs: the guard has not been fixed, so the rule task stays.

Stand-ins and where they fall short, checked on an ignored file `bin/S-0070/ign.txt` and a non-ignored `keep-probe.txt` (both removed):

- For `for-each-ref`: `git branch --list [pattern]` lists local branches, `git branch -r` remote ones, `git tag --list [pattern]` tags, each with `--format='%(refname:short)'`. They answer for `refs/heads`, `refs/remotes`, and `refs/tags` only. They give no other ref, such as `refs/notes` or `refs/stash`. A branch checked out in another worktree shows with a leading `+`.
- For `check-ignore`: `git ls-files --others --ignored --exclude-standard -- <path>` prints the path when it is ignored and untracked, and nothing when it is not. It cannot tell an ignored path from one that does not exist (both print nothing, exit 0), and it names no pattern, which `check-ignore -v` does. It does not report an ignored path that is tracked.
- `git status --porcelain --ignored -- <path>` prints `!!` for an ignored path, but collapses an ignored folder's contents: asked for `bin/S-0070/ign.txt` it printed `!! bin/`. Use the ls-files form for a file.
- To find the pattern that ignores a path, read `.gitignore`; or ask the story's agent, whose own calls the guard passes.
