---
id: I-0035
title: The TypeScript client's npm package ships its compiled tests and test fixtures, because package.json publishes all of dist
class: defect
status: open
count: 1
first_reported: 2026-12-07T19:33:36Z
last_reported: 2026-12-07T19:33:36Z
updated: 2026-12-07T21:27:23Z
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
