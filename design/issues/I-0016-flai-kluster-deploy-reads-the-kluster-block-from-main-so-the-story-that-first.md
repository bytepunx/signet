---
id: I-0016
title: "flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges"
class: efficiency
status: closed
count: 1
cost: 15m
first_reported: 2026-11-09T04:49:37Z
last_reported: 2026-11-09T04:49:37Z
updated: 2026-12-08T04:01:22Z
---

# I-0016 flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges

## Description
flai kluster deploy reads the kluster: block from main, so the story that first writes deploy cannot be deployed before it merges

## Instances

### 2026-11-09T04:49:37Z
Story: S-0035.
S-0035 adds build, deploy, and teardown to signet's kluster: block. Its criterion 3 (a story in review deploys into its namespace) could not be proved by flai: 'flai kluster deploy S-0035' exits 'the kluster: block of system-flow.yaml names no deploy command' because main's block has only config. The operator ran the story's scripts by hand with flai's variables and the ctr import load step. Either flai reads the block from the checkout being deployed, or the design says the first deploy story is proved by hand.

## Impact
Every project's first kluster deploy story hits this once; a redeploy after a block change on a story branch hits it again.

- time_lost_per_cycle: 15m

## Remediation

Story S-0052 remediates this issue, created from it at 2026-12-07T23:52:33Z.
Closed 2026-12-08T04:01:22Z: main's kluster: block has named build, deploy, and teardown since S-0035, so the first-deploy case cannot recur here. flai 1.115.16 still takes the block from main: a probe on 2026-12-08 added --dry-run to the branch's deploy command and the deploy installed for real. A branch's change to a script is deployed; its change to the block is not. S-0052 added a project rule in design/conventions/work-management.md that keeps the block naming the three scripts, and docs/operators/kluster.md says how the operator tries a block change by hand before acceptance. Reading the block from the checkout being deployed is a flai change, which belongs to system-flow.
