---
id: T-0158
type: task
nature: remediation
title: Put the generated stubs into the Python wheel and sdist
status: done
parent: S-0042
owner: alex
created: 2026-12-07T01:38:20Z
updated: 2026-12-07T01:46:19Z
transitions:
  - to: ready
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: in-progress
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: done
    at: 2026-12-07T01:46:19Z
    by: agent-S-0042
stream: S-0042
tags: []
touches: [client-python/pyproject.toml, scripts/test-client-python.sh, scripts/check-client-python-dist.sh, ".github/workflows/release-client-python.yml"]
usage:
  source: log
  seconds: 475
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 7
      output: 3003
      cache_read: 749459
      cache_write: 18984
      cost: 0.1777
---
# T-0158 Put the generated stubs into the Python wheel and sdist

## Work

Hatchling leaves out what git ignores, and the generated stubs are ignored, so the wheel lacks `signet/v1/`. Include them. Check the built distributions in the test script too, so that CI catches it before a tag does.

Waits for no task.

## Done when

- The wheel and sdist hold `signet/v1/`, `admin/v1/`, and `signet_client/`
- The check fails against the old `pyproject.toml`

## Notes
