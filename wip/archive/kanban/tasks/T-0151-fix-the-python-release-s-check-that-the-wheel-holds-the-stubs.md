---
id: T-0151
type: task
nature: remediation
title: Fix the Python release's check that the wheel holds the stubs
status: cancelled
parent: S-0042
owner: alex
created: 2026-12-07T01:37:57Z
updated: 2026-12-07T01:47:39Z
transitions:
  - to: cancelled
    at: 2026-12-07T01:47:39Z
    by: agent-S-0042
stream: S-0042
tags: [client-python, ci]
touches: [".github/workflows/release-client-python.yml"]
---
# T-0151 Fix the Python release's check that the wheel holds the stubs

## Work

Run 47720034733 fails with `wheel lacks signet/v1/`. The step greps the output of `python -m zipfile -l` for the path with a space before it, but that listing starts each line with the file name, so the check can never match. Anchor the match at the start of the line, or read the names with `zipfile.ZipFile.namelist()`. Then confirm that the wheel really holds the generated stubs.

Waits for no task.

## Done when

- The workflow's build and check steps, run locally in Docker, pass on a wheel that holds `signet/v1/`, `admin/v1/`, and `signet_client/`.
- The same check fails on a wheel built without the stubs.

## Notes
- 2026-12-07T01:47:39Z: moved to cancelled: duplicate of the story agent's tasks T-0156 to T-0160
