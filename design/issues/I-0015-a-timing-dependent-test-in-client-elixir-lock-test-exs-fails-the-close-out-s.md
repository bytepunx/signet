---
id: I-0015
title: A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier
class: defect
status: open
count: 2
cost: 8m
first_reported: 2026-11-08T01:05:14Z
last_reported: 2026-12-06T08:56:02Z
updated: 2026-12-06T08:56:12Z
---

# I-0015 A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier

## Description
A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier

## Instances

### 2026-11-08T01:05:14Z
Story: S-0035.
S-0035 close-outs, 2026-11-08: three runs stopped at the test tier on one failing test (in the first two runs; the third is assumed the same) in client-elixir/test/signet/restart/lock_test.exs (Signet.Restart.LockTest, 96 tests, 1 failure), at line 133 in the first run and line 125 in the second; the third run also ended with 1 failure in client-elixir, and its output did not show the test's line. The story changes no Elixir file. The tests use async: true with Process.sleep and a polling eventually/2 of 50 x 10ms, and ran while other tiers loaded the host, so the failure looks timing-dependent. Rerunning is the only workaround; the failure blocks the close-out each time.

### 2026-12-06T08:56:02Z
Story: S-0028.
S-0028 close-out, 2026-12-06: stopped at the test tier on one failing test in client-elixir/test/signet/restart/lock_test.exs (acquired/2, lines 22 and 142; 96 tests, 1 failure). The story changes no Elixir file. An earlier flai test run of the same tier in the same worktree failed there once and passed once.

## Remediation

Story S-0039 remediates this issue, created from it at 2026-12-06T08:56:12Z.
