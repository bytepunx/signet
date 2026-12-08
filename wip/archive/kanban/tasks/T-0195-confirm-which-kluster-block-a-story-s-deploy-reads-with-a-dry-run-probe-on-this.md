---
id: T-0195
type: task
nature: research
title: "Confirm which kluster: block a story's deploy reads, with a dry-run probe on this branch"
status: done
parent: S-0052
owner: alex
created: 2026-12-07T23:54:54Z
updated: 2026-12-08T04:00:32Z
transitions:
  - to: ready
    at: 2026-12-08T03:52:07Z
    by: agent-S-0052
  - to: in-progress
    at: 2026-12-08T03:52:07Z
    by: agent-S-0052
  - to: done
    at: 2026-12-08T04:00:32Z
    by: agent-S-0052
stream: S-0052
tags: [kluster]
usage:
  source: log
  seconds: 505
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 92
      output: 21031
      cache_read: 6996207
      cache_write: 118843
      cost: 1.3855
---
# T-0195 Confirm which kluster: block a story's deploy reads, with a dry-run probe on this branch

## Work

I-0016 was seen on 2026-11-09. This host now runs a later flai, so confirm the behaviour before writing about it.

1. On the story branch, set `deploy: [scripts/kluster-deploy.sh, --dry-run]` in the `kluster:` block of `system-flow.yaml`, and commit it. The dry run writes nothing to the cluster.
2. Ask `flai serve` for the story's deploy with `kluster_deploy`, wait for its outcome, and read `flai kluster log S-0052 --step deploy`.
3. A log line `[3/5] helm template` means the branch's block was read. A line `[3/5] helm upgrade --install` means main's was.
4. Revert the probe in a new commit, and tear the namespace down with `kluster_teardown`.

If the branch's block was read, flai no longer behaves as I-0016 says: tell the operator on the plan thread, and do the next task as a statement of that, with no limit and no hand procedure.

If the job is refused, or fails before the deploy step, record why and ask the operator on a thread. Do not run `flai kluster deploy` without `--job`: `flai guard` refuses it.

## Done when

- The narrative's `## Decisions` says which block was read, with the probe commit and the log line.
- `git diff main -- system-flow.yaml` shows no change to the `kluster:` block.
- The story holds no kluster namespace.

## Notes
