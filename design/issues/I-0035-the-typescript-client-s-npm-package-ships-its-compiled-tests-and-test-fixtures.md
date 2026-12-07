---
id: I-0035
title: The TypeScript client's npm package ships its compiled tests and test fixtures, because package.json publishes all of dist
class: defect
status: closed
count: 1
first_reported: 2026-12-07T19:33:36Z
last_reported: 2026-12-07T19:33:36Z
updated: 2026-12-07T21:38:52Z
---

# I-0035 The TypeScript client's npm package ships its compiled tests and test fixtures, because package.json publishes all of dist

## Description
The TypeScript client's npm package ships its compiled tests and test fixtures, because package.json publishes all of dist

## Instances

### 2026-12-07T19:33:36Z
Story: S-0044.
client-typescript/package.json has files: ["dist"], and tsc compiles *.test.ts and src/fake-workload-api.ts into dist. The fixture imports devDependencies a consumer does not install. Nothing exported from index.ts imports it, so no consumer breaks.

## Remediation

Story S-0049 remediates this issue, created from it at 2026-12-07T21:27:23Z.
Closed 2026-12-07T21:38:52Z: S-0049: `files` in `client-typescript/package.json` now excludes `dist/**/*.test.*` and `dist/fake-workload-api.*`, and `client-typescript/src/package.test.ts` fails when `npm pack` would publish either, or a module that imports what a consumer does not get. The fix reaches npm with the next `client-typescript` release; versions already published keep the files.
