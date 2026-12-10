---
id: D-0079
title: A timer on tokio's clock can fire while the wall clock still reads short, so the Rust client's expiring stream ends reads, writes, and flushes on whichever clock gets there first, and stays ended
kind: cause
sources: [I-0061, S-0086]
topics: [client-rust, rust, spiffe, security]
paths: [client-rust/src/expiry.rs, client-rust/README.md]
date: 2026-12-10
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0079 A timer on tokio's clock can fire while the wall clock still reads short, so the Rust client's expiring stream ends reads, writes, and flushes on whichever clock gets there first, and stays ended

`expiry::tests::a_stream_carries_data_until_its_end_then_fails` failed once, in S-0084. `ExpiringStream::poll_read` ended on tokio's timer or the wall clock, but `poll_write` and `poll_flush` asked the wall clock only. The timer runs on the monotonic clock, so a wall clock behind it, as after a clock adjustment on this WSL2 host, let a write through after reads had failed.

S-0086 gave reads, writes, and flushes one end test: the wall clock at `end`, or tokio's clock at the timer's deadline, latched. A wall clock set back does not reopen the stream. It wrote no ADR, because ADR-0009 already says nothing is sent after the end.

To test the two clocks apart, use `#[tokio::test(start_paused = true)]`. Tokio's clock then jumps to the timer while the wall clock is still short, or stands still while a thread sleep takes the wall clock past the end. An end already past tests nothing about the wall clock, because the deadline check alone satisfies it.

Sources: I-0061, S-0086 (`wip/archive/agents/S-0086.md`, Decisions).
