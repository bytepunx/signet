---
id: T-0203
type: task
nature: improvement
title: The tier test fails when a failing component's output is lost behind a later one's
status: done
parent: S-0055
owner: alex
created: 2026-12-07T23:55:03Z
updated: 2026-12-08T02:49:58Z
transitions:
  - to: ready
    at: 2026-12-08T02:46:02Z
    by: agent-S-0055
  - to: in-progress
    at: 2026-12-08T02:46:03Z
    by: agent-S-0055
  - to: done
    at: 2026-12-08T02:49:58Z
    by: agent-S-0055
stream: S-0055
tags: [scripts, ci]
touches: [scripts/test-tiers.sh]
usage:
  source: log
  seconds: 235
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 30
      output: 7581
      cache_read: 1647691
      cache_write: 55967
      cost: 0.4537
---
# T-0203 The tier test fails when a failing component's output is lost behind a later one's

## Work

Add a case to `scripts/test-tiers.sh` that reproduces I-0022 with the real `flai test` in its scratch repository.

- Replace the fake `scripts/test-client-rust.sh` with one that prints a marker line and exits 1.
- Make the fakes of the components `test.sh` runs after it print more than 20 lines each and pass.
- Run `flai test --all --json`. It must exit 1, name the `client-rust` tier as failed, and carry the marker in that tier's finding.
- Fail the case when any tier's command is `scripts/test.sh`, since one tier over the whole suite is what lost the cause.

flai keeps the last 20 lines of a failing `plain` tier. With one tier per script they are the failing script's own. The change that gave each script a tier is S-0048, already on main, so this task adds no fix to the manifest.

This task waits for none.

## Done when

- `scripts/test-tiers.sh` passes against `system-flow.yaml`.
- Run against a manifest with no `tests` block, such as `system-flow.yaml` as it was before S-0048, the new case fails because the marker is missing.
- The script's header comment names I-0022.

## Notes
