---
id: T-0216
type: task
nature: improvement
title: Tell a story's agent to ask for a kluster deploy only when the branch or a criterion needs one
status: done
parent: S-0059
owner: alex
created: 2026-12-07T23:55:57Z
updated: 2026-12-08T02:54:30Z
transitions:
  - to: ready
    at: 2026-12-08T02:54:03Z
    by: agent-S-0059
  - to: in-progress
    at: 2026-12-08T02:54:03Z
    by: agent-S-0059
  - to: done
    at: 2026-12-08T02:54:30Z
    by: agent-S-0059
stream: S-0059
tags: [kluster, documentation]
touches: [design/conventions/work-management.md, docs/operators/kluster.md]
after: [T-0215]
usage:
  source: log
  seconds: 27
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 1894
      cache_read: 358903
      cache_write: 12820
      cost: 0.1047
---
# T-0216 Tell a story's agent to ask for a kluster deploy only when the branch or a criterion needs one

## Work

This waits for T-0215, whose script and answers the rule names.

Add a rule below the marker of `design/conventions/work-management.md`, under `## Project additions`. flai's story pack asks every story to deploy and check its namespace before review. The rule narrows that:

- Before asking for a deploy or a checks run, run `scripts/kluster-needed.sh` in the story's worktree.
- Ask only when it says a deploy is needed, or when an acceptance criterion can be verified only against a running system.
- Otherwise ask for none, and say so in the narrative's `## Decisions`.
- Once a deployed namespace has verified what it was for, tear it down with `flai kluster teardown S-nnnn --job`, so that another story can have it.

In `docs/operators/kluster.md`, say when a story's agent asks for a deploy, that stories in progress share `kluster.agent_namespaces` namespaces, and that `flai serve`'s own deploy of a story in review is unchanged. Bump the `updated` date of each file.

## Done when

- A story primed after the change reads the rule in its pack.
- The operator guide says when a story deploys and how many can hold a namespace at once.
- `flai check --strict` and `scripts/lint-md.sh` pass.

## Notes
