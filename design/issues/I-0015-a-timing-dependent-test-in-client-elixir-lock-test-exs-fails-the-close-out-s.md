---
id: I-0015
title: A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier
class: defect
status: open
count: 1
cost: 10m
first_reported: 2026-11-08T01:05:14Z
last_reported: 2026-11-08T01:05:14Z
updated: 2026-11-08T01:05:14Z
---

# I-0015 A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier

## Description
A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier

## Instances

### 2026-11-08T01:05:14Z
Story: S-0035.
S-0035 close-outs, 2026-11-08: three runs stopped at the test tier on one failing test in client-elixir/test/signet/restart/lock_test.exs (Signet.Restart.LockTest, 96 tests, 1 failure), at line 133, 125, and then a third line. The story changes no Elixir file. The tests use async: true with Process.sleep and a polling eventually/2 of 50 x 10ms, and ran while other tiers loaded the host, so the failure looks timing-dependent. Rerunning is the only workaround; the failure blocks the close-out each time.

## Remediation
