---
id: I-0015
title: A timing-dependent test in client-elixir lock_test.exs fails the close-out's test tier
class: defect
status: closed
count: 13
cost: 7m
first_reported: 2026-11-08T01:05:14Z
last_reported: 2026-12-06T22:33:18Z
updated: 2026-12-06T22:33:18Z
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

### 2026-12-06T09:03:41Z
Story: S-0036.
S-0036 close-out, 2026-12-06: the test tier stopped at client-elixir (96 tests, 2 failures, restart_test.exs:135 and lock_test.exs). Two earlier whole-tier runs of scripts/test.sh in the worktree failed the same way while other stories' tiers loaded the host; scripts/test-client-elixir.sh alone passed (96 tests, 0 failures). The story changes no Elixir file.

### 2026-12-06T21:36:19Z
Story: S-0033.
S-0033 close-out, 2026-12-06T21:18Z (job S-0033-20261206T211821Z): stopped at the test tier on one failing test in client-elixir/test/signet/restart/lock_test.exs (acquired/2, lines 22 and 125; 96 tests, 1 failure). S-0033 changes no Elixir file. A flai test run of S-0033 at 08:46Z failed the same way (line 133), and the close-out at 08:51Z passed.

### 2026-12-06T21:40:40Z
Story: S-0037.
S-0037 close-out, 2026-12-06T21:36Z at 6e4f443: stopped at the test tier on one failing test in client-elixir/test/signet/restart/lock_test.exs (acquired/2, lines 22 and 156; 96 tests, 1 failure). The story changes no Elixir file. S-0039 is in progress to fix it.

### 2026-12-06T21:40:43Z
Story: S-0036.
Occurred again.

### 2026-12-06T21:44:51Z
Story: S-0036.
Occurred again.

### 2026-12-06T21:48:27Z
Story: S-0037.
S-0037 close-out, second run, 2026-12-06T21:44Z at 307dc3f: stopped again at the test tier on one failing test in client-elixir/test/signet/restart/lock_test.exs (acquired/2, lines 22 and 142; 96 tests, 1 failure), with other stories' agents running on the host.

### 2026-12-06T21:51:35Z
Story: S-0036.
Occurred again.

### 2026-12-06T21:51:56Z
Story: S-0037.
S-0037 close-out, third run, 2026-12-06T21:48Z at 76eaed2: stopped again at the test tier on one failing test in client-elixir/test/signet/restart/lock_test.exs (acquire/2, lines 17 and 83; 96 tests, 1 failure), while S-0039's CPU-load runs were on the host.

### 2026-12-06T21:52:10Z
Story: S-0022.
flai test on S-0022's two markdown paths failed the test tier after 4m52s: client-elixir, 96 tests, 2 failures, one at test/signet/restart_test.exs:76, not lock_test.exs. S-0022 changes no client code. scripts/test-client-elixir.sh run alone right after passed, 96 tests, 0 failures, with the host's load average between 23 and 32. The second failing test's name was cut from the findings.

### 2026-12-06T21:56:11Z
Story: S-0022.
The close-out of S-0022, a docs-only branch, stopped at the test tier after 3m16s: client-elixir, 96 tests, 1 failure, at test/signet/restart/lock_test.exs:133 through acquired/2 (line 22). Load average about 25.

### 2026-12-06T22:14:04Z
Story: S-0022.
A second close-out of S-0022, run after S-0039's stress runs had ended, stopped at the test tier after 4m10s: client-elixir, 96 tests, 1 failure, at test/signet/restart/lock_test.exs:83 through acquire/2. Load average was 8 when it was requested and 33 when it ended. S-0039's fix was not on main yet.

### 2026-12-06T22:25:09Z
Story: S-0023.
S-0023: flai test on the scripts T-0128 changed ran scripts/test.sh, and client-elixir failed with 96 tests, 1 failure, at test/signet/restart/lock_test.exs:83, before S-0039's fix was on main. Every other component passed.

### 2026-12-06T22:33:18Z
Story: S-0038.
flai test on client-rust paths ran scripts/test.sh; only client-elixir failed, lock_test.exs:125 (96 tests, 1 failure).

## Impact
S-0036 close-out, 2026-12-06T21:36Z, at eb5ec87 after the rebase onto main: the test tier stopped at client-elixir (96 tests, 1 failure, test/signet/restart/lock_test.exs:46) while other stories' agents were running on the host. The story changes no Elixir file.

S-0036 close-out, 2026-12-06T21:40Z, at 2b2cd03: a second consecutive stop at client-elixir (96 tests, 1 failure, test/signet/restart/lock_test.exs:149) with other stories' agents running on the host. The story changes no Elixir file. S-0039 is working the fix.

S-0036 close-out, 2026-12-06T21:47Z, at 1d5d981: a third consecutive stop at client-elixir (96 tests, 2 failures; lock_test.exs:76 timed out in assert_receive {:lock_opened, ...} at lock_test.exs:17), while S-0039 was reproducing the flake under CPU load. The story changes no Elixir file.

## Remediation

Story S-0039 remediates this issue, created from it at 2026-12-06T08:56:12Z.
Closed 2026-12-06T22:13:19Z: Fixed by S-0039. The restart tests waited for messages under ExUnit's default 100 ms assert_receive timeout, which a loaded host overruns before the fake lock stream opens. client-elixir/test/test_helper.exs now sets it to 5 s, the shorter per-assertion timeouts are gone, and the debounce and polling margins are wider. A fake stream that opens after 300 ms reproduces the failure in lock_test.exs. Under a 0.3 CPU limit the old tests failed 12 of 29 runs and the fixed tests 0 of 26.
