---
id: T-0234
type: task
nature: remediation
title: Make the chart's Helm test fail when the workload port cannot be reached
status: done
parent: S-0066
owner: alex
created: 2026-12-09T00:26:18Z
updated: 2026-12-09T00:26:51Z
transitions:
  - to: ready
    at: 2026-12-09T00:26:21Z
    by: agent-S-0066
  - to: in-progress
    at: 2026-12-09T00:26:21Z
    by: agent-S-0066
  - to: done
    at: 2026-12-09T00:26:51Z
    by: agent-S-0066
stream: S-0066
tags: []
touches: [server/deploy/helm/signet/templates/tests/test-connection.yaml, scripts/check-server-chart.sh, scripts/README.md]
usage:
  source: log
  seconds: 30
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 2204
      cache_read: 519296
      cache_write: 9250
      cost: 0.1098
---
# T-0234 Make the chart's Helm test fail when the workload port cannot be reached

## Work

The test pod of `templates/tests/test-connection.yaml` runs `nc` and then `echo` with no `set -e`, so it exits 0 whether or not the port answers. Found by T-0233: the Helm test passed against a Service with no endpoints. Add `set -e`, and a check in `scripts/check-server-chart.sh` that runs the rendered script with an `nc` that fails.

Waits for nothing. T-0233 now waits for it: its failing run of the Helm test needs the fixed chart.

## Done when

- `scripts/check-server-chart.sh` fails on the chart as it was, and passes with the fix.

## Notes
