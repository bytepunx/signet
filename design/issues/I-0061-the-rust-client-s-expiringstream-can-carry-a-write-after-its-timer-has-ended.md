---
id: I-0061
title: The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times
class: defect
status: closed
count: 1
cost: 3m
first_reported: 2026-12-10T21:43:50Z
last_reported: 2026-12-10T21:43:50Z
updated: 2026-12-10T22:10:46Z
---

# I-0061 The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times

## Description
The Rust client's ExpiringStream can carry a write after its timer has ended reads, so its expiry test fails at times

## Instances

### 2026-12-10T21:43:50Z
Story: S-0084.
`flai test` on client-rust failed once in `expiry::tests::a_stream_carries_data_until_its_end_then_fails`, at `client-rust/src/expiry.rs:354`: `assert!(stream.write_all(b"late").await.is_err())`. S-0084 does not change that file. The two reads before it had failed as expected. Cause, found by reading and not reproduced on demand: `ExpiringStream::poll_read` ends on the tokio timer or the wall clock (`over()`), while `poll_write` and `poll_flush` check only `over()`. The timer runs on the monotonic clock, so when the wall clock is behind it, as after a clock adjustment on this WSL2 host, reads fail and writes still go through until the wall clock reaches the end. Possible fix: latch the end once the timer fires, and have writes and flushes honour it.

## Remediation

Story S-0086 remediates this issue, created from it at 2026-12-10T21:51:06Z.
Closed 2026-12-10T22:10:46Z: Fixed by S-0086: ExpiringStream in client-rust/src/expiry.rs now ends reads, writes, and flushes on whichever of the wall clock and tokio's clock reaches the end first, and stays ended. The test expiry::tests::a_stream_whose_timer_has_fired_sends_nothing_though_the_wall_clock_is_early reproduces the cause: it failed before the fix.
