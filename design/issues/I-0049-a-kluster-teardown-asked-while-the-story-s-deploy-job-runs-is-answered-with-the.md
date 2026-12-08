---
id: I-0049
title: A kluster teardown asked while the story's deploy job runs is answered with the deploy job and queues nothing
class: defect
status: closed
count: 1
cost: 3m
first_reported: 2026-12-08T03:56:26Z
last_reported: 2026-12-08T03:56:26Z
updated: 2026-12-08T05:40:56Z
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
Closed 2026-12-08T05:40:56Z: S-0065: a project rule, under Project additions in design/conventions/work-management.md, has a story's agent ask for a kluster teardown only once every deploy or checks job of the story has ended, and read the answer for a job other than a teardown; docs/operators/kluster.md says the same. flai itself is unchanged: on 1.115.17 (commit 5ce0bdda2), a teardown asked while S-0065-deploy-20261208T053602Z ran was answered with that job and queued nothing. What stays flai's, in system-flow: queue such a teardown behind the story's deploy or checks job, or refuse it, and correct the tool's description of started false.
