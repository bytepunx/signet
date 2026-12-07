---
id: T-0150
type: task
nature: remediation
title: "Have the C# release find NUGET_USER, and say so plainly when it is missing"
status: cancelled
parent: S-0042
owner: alex
created: 2026-12-07T01:37:54Z
updated: 2026-12-07T01:47:39Z
transitions:
  - to: cancelled
    at: 2026-12-07T01:47:39Z
    by: agent-S-0042
stream: S-0042
tags: [client-csharp, ci]
touches: [".github/workflows/release-client-csharp.yml"]
---
# T-0150 Have the C# release find NUGET_USER, and say so plainly when it is missing

## Work

Run 47720030605 fails in `NuGet/login` with `Input required and not supplied: user`. `scripts/set-release-secrets.sh check` reports `NUGET_USER` missing, from the repository and the organization. Setting it, and registering the trusted publishing policy on nuget.org, are the operator's: ask on a thread on the story. In the workflow, fail early with a message that names `NUGET_USER` when it is empty.

Waits for no task.

## Done when

- The workflow stops before the tests with a message naming `NUGET_USER` when the secret is empty.
- `scripts/set-release-secrets.sh check` reports `NUGET_USER` present.

## Notes
- 2026-12-07T01:47:39Z: moved to cancelled: duplicate of the story agent's tasks T-0156 to T-0160
