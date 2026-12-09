---
id: T-0231
type: task
nature: feature
title: Name the checks in system-flow.yaml and give their test a tier
status: done
parent: S-0066
owner: alex
created: 2026-12-09T00:12:15Z
updated: 2026-12-09T00:15:28Z
transitions:
  - to: ready
    at: 2026-12-09T00:15:16Z
    by: agent-S-0066
  - to: in-progress
    at: 2026-12-09T00:15:16Z
    by: agent-S-0066
  - to: done
    at: 2026-12-09T00:15:28Z
    by: agent-S-0066
stream: S-0066
tags: []
touches: [system-flow.yaml, scripts/test.sh]
after: [T-0230]
usage:
  source: log
  seconds: 12
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 6
      output: 2592
      cache_read: 610800
      cache_write: 10880
      cost: 0.1291
---
# T-0231 Name the checks in system-flow.yaml and give their test a tier

## Work

Add a `checks:` list to `system-flow.yaml` naming `scripts/kluster-checks.sh`, a `kluster-checks` tier for its test, and `checks` to the kluster test loop of `scripts/test.sh`.

Waits for T-0230: `scripts/test-tiers.sh` fails when `test.sh` runs a script that is not there.

## Done when

- `scripts/test-tiers.sh` passes.
- `flai check --strict` takes the manifest.

## Notes
