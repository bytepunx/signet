---
id: I-0049
title: A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing
class: defect
status: open
count: 1
cost: 3m
first_reported: 2026-12-08T03:56:26Z
last_reported: 2026-12-08T03:56:26Z
updated: 2026-12-08T05:28:58Z
---

# I-0049 A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing

## Description
A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing

## Instances

### 2026-12-08T03:56:26Z
Story: S-0052.
flai 1.115.16. With the deploy job S-0052-deploy-20261208T035213Z running, the MCP tool kluster_teardown answered kind teardown, job S-0052-deploy-20261208T035213Z, job_kind deploy, started false. No teardown job was queued, so the namespace would have stayed. The tool's description says started false means a teardown job of the story was already queued or running. Asked again after the deploy ended, it queued S-0052-teardown-20261208T035459Z. The change belongs to flai, in system-flow; here, ask for the teardown once the deploy's kluster event has come.

## Remediation

Story S-0065 remediates this issue, created from it at 2026-12-08T05:28:58Z.
