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
