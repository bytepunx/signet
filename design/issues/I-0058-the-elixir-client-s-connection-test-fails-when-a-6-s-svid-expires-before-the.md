---
id: I-0058
title: The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host
class: defect
status: closed
count: 1
cost: 5m
first_reported: 2026-12-09T05:32:56Z
last_reported: 2026-12-09T05:32:56Z
updated: 2026-12-09T09:34:25Z
---

# I-0058 The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host

## Description
The Elixir client's connection test fails when a 6 s SVID expires before the test connects, under a loaded host

## Instances

### 2026-12-09T05:32:56Z
Story: S-0077.
S-0077's close-out stopped at the client-elixir tier: connection_test.exs:119 ('a connection is closed ahead of its SVID's expiry') got 'no unexpired X.509-SVID from the SPIFFE workload API' while the tiers of other stories ran. The test issues an SVID valid for @short = 6 s and connects after; a slow start leaves nothing unexpired. The same tier passed when run again at the same head, so the failure is a flake and unrelated to S-0077's changes.

## Remediation

Story S-0080 remediates this issue, created from it at 2026-12-09T06:12:07Z.
Closed 2026-12-09T09:34:25Z: S-0080: the connection test's short SVIDs lived 6 s, 5 s of them usable before the client's connection closes a second ahead of expiry, so a host stalled past 5 s failed the test. T-0297 gave them 12 s and widened the waits after a close to 25 s; client-elixir/lib is unchanged. The test file passed alone and 3 of 3 runs under a load average above 60.
