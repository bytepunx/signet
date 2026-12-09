---
id: D-0068
title: "The chart's Helm test could not fail before S-0066, because its `sh -c` script had no `set -e` and ended in `echo`, so an earlier pass shows only that the pod ran"
kind: cause
sources: [I-0050, S-0066]
topics: [kluster, testing, deployment, server]
paths: [server/deploy/helm/signet/templates/tests/test-connection.yaml, scripts/check-server-chart.sh, scripts/kluster-checks.sh]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0068 The chart's Helm test could not fail before S-0066, because its `sh -c` script had no `set -e` and ended in `echo`, so an earlier pass shows only that the pod ran

The test pod ran `nc -z` and then `echo` in `sh -c`, so it exited with the status of `echo` whatever `nc` found. In S-0066's namespace `helm test` reported Succeeded against a Service with no endpoints. The `helm test` passes the operator saw by hand for S-0054 to S-0060 are no evidence that signet answered.

S-0066 added `set -e` to the script. Step 6 of `scripts/check-server-chart.sh` runs the rendered script with a stand-in `nc` that fails, and then one that succeeds.

The story's touches did not name `server/`, and its agent fixed the pod there anyway, as a task of its own:

> the checks run that Helm test, and one that cannot fail defeats the goal. It makes S-0066 touch the server component, so the next publish patches it.

alex accepted the story.

Sources: I-0050, S-0066 (`wip/archive/agents/S-0066.md`, Decisions).
