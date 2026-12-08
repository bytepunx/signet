---
id: T-0207
type: task
nature: improvement
title: The documents say why each test script keeps its own tier
status: backlog
parent: S-0055
owner: alex
created: 2026-12-07T23:55:06Z
updated: 2026-12-07T23:55:06Z
transitions: []
stream: S-0055
tags: [docs]
touches: [scripts/README.md, design/system/release.md, docs/contributors/index.md]
after: [T-0203]
---
# T-0207 The documents say why each test script keeps its own tier

## Work

Say in three places that a failing tier's report is the tail of that one script's output, so each script keeps its own tier and no tier runs `scripts/test.sh` (I-0022).

- `design/system/release.md`, under "Tests before review", with its `updated` date.
- `docs/contributors/index.md`, under "Which tests a change runs", with its `updated` date.
- `scripts/README.md`, the `test-tiers.sh` row.

This task waits for T-0203, because it describes what that case checks.

## Done when

- The three documents say what T-0203's case checks, each once and briefly.
- `scripts/lint-md.sh` passes.

## Notes
