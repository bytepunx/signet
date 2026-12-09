---
id: I-0059
title: flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running
class: blocker
status: closed
count: 1
first_reported: 2026-12-09T15:15:29Z
last_reported: 2026-12-09T15:15:29Z
updated: 2026-12-09T18:37:26Z
---

# I-0059 flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running

## Description
flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running

## Instances

### 2026-12-09T15:15:29Z
Story: S-0079.
2026-12-09: scripts/kluster-needed.sh answered no deploy needed for S-0079 (markdown only, no criterion needs a running system), so none was asked for. On the move to review flai serve deployed it anyway (ADR-0292) and the deploy failed at the up step: kluster status could not reach the Docker daemon at /var/run/docker.sock. flai sent S-0079 back to in-progress on TH-0104. The cause is outside the story; docker answered when the agent looked later. The deploy of a story that needs none still sends it back.

## Remediation

Story S-0081 remediates this issue, created from it at 2026-12-09T18:06:22Z.
Closed 2026-12-09T18:37:26Z: S-0081 added scripts/kluster-ready.sh with scripts/test-kluster-ready.sh, and a rule in design/conventions/work-management.md, with a runbook section in docs/operators/kluster.md. A story's agent now runs the script before the move to review and, when the Docker daemon or the cluster does not answer, asks the operator on a thread, so it sees the stopped daemon before flai serve's review deploy fails at its up step. The cause stays flai's and is not fixed here: flai serve deploys every story it moves to review (ADR-0292) and its up step runs kluster status before any script in the manifest, so no script here can skip it. What stays flai's: skipping the review deploy of a story that needs none, and telling a stopped daemon from a failed deploy; both are system-flow changes. A daemon that stops between the script's answer and the deploy still fails the deploy (D-0063).
