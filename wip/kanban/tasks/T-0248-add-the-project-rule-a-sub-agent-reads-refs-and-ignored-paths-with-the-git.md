---
id: T-0248
type: task
nature: improvement
title: "Add the project rule: a sub-agent reads refs and ignored paths with the git forms the guard passes"
status: done
parent: S-0070
owner: alex
created: 2026-12-09T00:40:44Z
updated: 2026-12-09T09:29:22Z
transitions:
  - to: ready
    at: 2026-12-09T09:29:08Z
    by: agent-S-0070
  - to: in-progress
    at: 2026-12-09T09:29:08Z
    by: agent-S-0070
  - to: done
    at: 2026-12-09T09:29:22Z
    by: agent-S-0070
stream: S-0070
tags: [flai, guard]
touches: [design/conventions/delegation.md]
after: [T-0246]
usage:
  source: log
  seconds: 14
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 4
      output: 596
      cache_read: 215113
      cache_write: 6955
      cost: 0.0553
---
# T-0248 Add the project rule: a sub-agent reads refs and ignored paths with the git forms the guard passes

## Work

This task waits for T-0246, since the rule names only the forms that task saw the guard pass.

Write the rule under `## Project additions` in `design/conventions/delegation.md`, which holds the baseline rules for what a sub-agent may run, and bump its `updated` date. Say, for every sub-agent:

- `flai guard` refuses it `git for-each-ref` and `git check-ignore`, although both only read (I-0042).
- The form to use in place of each, as T-0246 found it.
- What no passing form answers: read the ignore file for it, or ask the story's agent, whose own calls the guard passes.
- A refusal is not worked around by hiding the command from the guard.
- The rule goes once flai's guard passes the two commands.

## Done when

- The rule is under `## Project additions`, and the baseline above the marker is unchanged.
- `flai test design/conventions/delegation.md` passes.

## Notes
