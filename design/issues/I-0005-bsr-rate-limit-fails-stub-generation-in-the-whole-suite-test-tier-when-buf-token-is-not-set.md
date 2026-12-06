---
id: I-0005
title: BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set
class: blocker
status: closed
count: 1
cost: 30m
first_reported: 2026-10-28T05:55:16Z
last_reported: 2026-10-28T05:55:16Z
updated: 2026-12-06T22:26:10Z
---

# I-0005 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set

## Description
BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set

## Instances

### 2026-10-28T05:55:16Z
Story: S-0008.
S-0008 close-out: scripts/test-client-go.sh and five other components fail with 'resource_exhausted: too many requests' from the BSR when generating stubs, unauthenticated

## Remediation

Story S-0027 remediates this issue, created from it at 2026-11-05T19:25:57Z.
Closed 2026-12-06T22:26:10Z: S-0023, into which S-0027 was merged: the whole-suite test tier no longer calls the BSR for inputs it has generated before, with or without BUF_TOKEN, because scripts/buf-generate.sh caches its output for every worktree, and a rate-limited call is retried. The test is scripts/test-buf-generate.sh. Fix in the commit "fix: [S-0023] cache generated stubs and retry the BSR rate limit".
