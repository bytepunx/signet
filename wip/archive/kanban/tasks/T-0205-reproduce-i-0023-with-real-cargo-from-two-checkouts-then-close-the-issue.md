---
id: T-0205
type: task
nature: remediation
title: Reproduce I-0023 with real cargo from two checkouts, then close the issue
status: done
parent: S-0056
owner: alex
created: 2026-12-07T23:55:05Z
updated: 2026-12-08T02:55:07Z
transitions:
  - to: ready
    at: 2026-12-08T02:50:39Z
    by: agent-S-0056
  - to: in-progress
    at: 2026-12-08T02:50:39Z
    by: agent-S-0056
  - to: done
    at: 2026-12-08T02:55:07Z
    by: agent-S-0056
stream: S-0056
tags: [testing, docker]
touches: [design/issues/I-0023-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md, design/issues/summary.md]
after: [T-0201]
usage:
  source: log
  seconds: 268
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 22
      output: 6662
      cache_read: 1348525
      cache_write: 41533
      cost: 0.3592
---
# T-0205 Reproduce I-0023 with real cargo from two checkouts, then close the issue

## Work

It waits for T-0201, whose script it runs and whose fix the issue's closing reason names.

Repeat the instance from S-0038 with real Docker, using the story's worktree and a throwaway second checkout in a scratch directory:

1. Add a throwaway test to the sources of one checkout.
2. Build the other checkout, without that test, after those sources were written.
3. Run the first checkout filtered to the new test. It must run that one test, not find none.

Remove the throwaway test and the scratch checkout, and commit neither. Write what the run printed in this task's `## Notes`. Then tick the first criterion and close the issue with `flai issue close I-0023 --reason`, saying what fixed it, and tick the second.

## Done when

- The filtered run found the new test, and this task's Notes say so.
- I-0023 is closed with its reason, and `design/issues/summary.md` agrees.
- Neither checkout holds the throwaway test.

## Notes

Run on 2026-12-08 with real Docker: the worktree held a throwaway test appended to `client-rust/src/lib.rs`, and the second checkout under `bin/S-0056/` did not. Main's script ran against a throwaway volume.

The three steps run one after the other do not reproduce the bug, even with main's script. `scripts/buf-generate.sh` rewrites `src/gen` with a fresh modification time on every run, so the worktree recompiled and found its test. It reproduces when the other checkout builds between this run's stub generation and its cargo step, as two overlapping runs do. A fake `docker` on `PATH` forced that overlap by running the other checkout's whole run first.

| Case | Script | The worktree's filtered run printed |
|------|--------|-------------------------------------|
| In turn | main | `running 1 test`, `1 passed; 37 filtered out` |
| Overlapping | main | `running 0 tests`, `0 passed; 37 filtered out` |
| Overlapping | new | `running 1 test`, `1 passed; 37 filtered out` |
| In turn | new | `running 1 test`, `1 passed; 37 filtered out` |

The throwaway test, the second checkout, its build directory, and the throwaway volume are removed.
