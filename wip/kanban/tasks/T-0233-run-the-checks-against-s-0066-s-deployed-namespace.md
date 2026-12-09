---
id: T-0233
type: task
nature: feature
title: Run the checks against S-0066's deployed namespace
status: in-progress
parent: S-0066
owner: alex
created: 2026-12-09T00:12:16Z
updated: 2026-12-09T00:16:41Z
transitions:
  - to: ready
    at: 2026-12-09T00:16:41Z
    by: agent-S-0066
  - to: in-progress
    at: 2026-12-09T00:16:41Z
    by: agent-S-0066
stream: S-0066
tags: []
after: [T-0230, T-0231]
---
# T-0233 Run the checks against S-0066's deployed namespace

## Work

Ask flai serve to deploy S-0066 and run `scripts/kluster-checks.sh` in its namespace with `flai kluster exec`, once passing and once failing, then tear the namespace down.

Waits for T-0230, the script, and T-0231: the deploy is of the branch's head, which must hold both.

## Done when

- The script passes against the deployed namespace.
- A real failure names its step and cause.
- The namespace's teardown is queued and passes.

## Notes
