---
id: T-0259
type: task
nature: improvement
title: Write the project rule for where a flai test probe may run
status: done
parent: S-0068
owner: alex
created: 2026-12-09T00:40:57Z
updated: 2026-12-09T09:29:08Z
transitions:
  - to: ready
    at: 2026-12-09T09:28:56Z
    by: agent-S-0068
  - to: in-progress
    at: 2026-12-09T09:28:56Z
    by: agent-S-0068
  - to: done
    at: 2026-12-09T09:29:08Z
    by: agent-S-0068
stream: S-0068
tags: [flai, testing]
touches: [design/conventions/tooling.md]
after: [T-0256]
usage:
  source: log
  seconds: 12
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 4
      output: 536
      cache_read: 181751
      cache_write: 5770
      cost: 0.0466
---
# T-0259 Write the project rule for where a flai test probe may run

## Work

It waits for T-0256, which shows the behaviour the rule states. Add the rule below the marker of `design/conventions/tooling.md`, under `## Project additions`, citing I-0041. Every agent reads that file, sub-agents too. Bump its `updated` date.

The rule says:

- `flai test` takes git's top level of the working directory as its root. So a scratch folder under a checkout, with no `.git` of its own, runs that checkout's real tiers, even with a manifest of its own.
- Probe `flai test` in a folder outside every checkout, set up as `scripts/test-tiers.sh` does, or in a scratch clone.
- Before running it in a scratch folder, check that `git -C <folder> rev-parse --show-toplevel` prints that folder.
- When `git init` is refused or no such folder is to be had, run no probe there and say so. A task sub-agent says so in its final message.
- Taking a scratch folder's own manifest as the root is a flai change, which belongs to system-flow.

## Done when

- The rule is below the marker and the baseline is unchanged.
- `flai test design/conventions/tooling.md` passes.

## Notes
