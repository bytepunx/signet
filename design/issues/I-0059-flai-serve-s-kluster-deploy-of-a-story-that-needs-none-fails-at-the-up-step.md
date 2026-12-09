---
id: I-0059
title: flai serve's kluster deploy of a story that needs none fails at the up step when the docker daemon is not running
class: blocker
status: open
count: 1
first_reported: 2026-12-09T15:15:29Z
last_reported: 2026-12-09T15:15:29Z
updated: 2026-12-09T18:06:22Z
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
