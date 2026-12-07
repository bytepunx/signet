---
id: T-0153
type: task
nature: remediation
title: Publish the TypeScript client with an npm that supports trusted publishing
status: cancelled
parent: S-0042
owner: alex
created: 2026-12-07T01:38:02Z
updated: 2026-12-07T01:47:39Z
transitions:
  - to: cancelled
    at: 2026-12-07T01:47:39Z
    by: agent-S-0042
stream: S-0042
tags: [client-typescript, ci]
touches: [".github/workflows/release-client-typescript.yml"]
---
# T-0153 Publish the TypeScript client with an npm that supports trusted publishing

## Work

Run 47720038296 signs the provenance and then fails with `E404` on the `PUT` of `@bytepunx/signet-client`. The runner used npm 10.9.9, and npm's trusted publishing needs 11.5.1 or later, so the likely cause is that the upload was not authenticated. Check that minimum against npm's documentation, then install a new enough npm, or use a Node release that ships one, before `npm publish`. The same `E404` also appears when the trusted publisher on npmjs.com does not name `bytepunx/signet` and this workflow file: ask the operator to confirm it on a thread on the story.

Waits for no task.

## Done when

- The workflow runs `npm publish` with an npm version that supports trusted publishing.
- The operator's answer about the trusted publisher on npmjs.com is recorded in the narrative.

## Notes
- 2026-12-07T01:47:39Z: moved to cancelled: duplicate of the story agent's tasks T-0156 to T-0160
