---
id: I-0050
title: The chart's Helm test succeeds when signet's workload port cannot be reached
class: defect
status: closed
count: 1
first_reported: 2026-12-09T00:26:49Z
last_reported: 2026-12-09T00:26:49Z
updated: 2026-12-09T00:26:55Z
---

# I-0050 The chart's Helm test succeeds when signet's workload port cannot be reached

## Description
The chart's Helm test succeeds when signet's workload port cannot be reached

## Instances

### 2026-12-09T00:26:49Z
Story: S-0066.
The test pod of server/deploy/helm/signet/templates/tests/test-connection.yaml ran `nc -z` and then `echo` in `sh -c` with no `set -e`, so it exited 0 whatever `nc` found. In S-0066's namespace `helm test` reported Succeeded against a Service with no endpoints. Every `helm test` run by hand before an acceptance, S-0054 to S-0060 among them, could not have failed.

## Remediation
Closed 2026-12-09T00:26:55Z: Fixed by S-0066: the test pod's script starts with `set -e`, and scripts/check-server-chart.sh runs it with an nc that fails, so a script that cannot fail stops the server tier.
