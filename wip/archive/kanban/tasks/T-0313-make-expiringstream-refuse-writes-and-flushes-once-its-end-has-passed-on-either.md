---
id: T-0313
type: task
nature: remediation
title: Make ExpiringStream refuse writes and flushes once its end has passed on either clock
status: done
parent: S-0086
owner: alex
created: 2026-12-10T21:53:47Z
updated: 2026-12-10T22:10:19Z
transitions:
  - to: ready
    at: 2026-12-10T22:06:59Z
    by: agent-S-0086
  - to: in-progress
    at: 2026-12-10T22:06:59Z
    by: agent-S-0086
  - to: done
    at: 2026-12-10T22:10:19Z
    by: agent-S-0086
stream: S-0086
tags: [client-rust]
touches: [client-rust/src/expiry.rs, client-rust/README.md]
usage:
  source: log
  seconds: 200
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 12
      output: 3939
      cache_read: 674341
      cache_write: 34357
      cost: 0.2404
---
# T-0313 Make ExpiringStream refuse writes and flushes once its end has passed on either clock

## Work

In `client-rust/src/expiry.rs`, `ExpiringStream::poll_read` ends on the tokio timer or the wall clock, while `poll_write` and `poll_flush` ask the wall clock only (`over()`). The timer runs on the monotonic clock, so a wall clock that is behind it lets writes through after reads have failed (I-0061). ADR-0009 says nothing is sent after the end.

- First write the test that reproduces it, and see it fail. Under `#[tokio::test(start_paused = true)]`, wrap a duplex with an end an hour ahead on the wall clock and read with nothing sent: tokio advances its own clock to the timer, so the read fails while the wall clock is still an hour early. A write and a flush after it must fail with `ConnectionReset`.
- Cover the write that comes first too: advance tokio's clock past the end with no read polled, and the write must fail.
- Fix it with one end test that all of `poll_read`, `poll_write`, and `poll_flush` ask: the wall clock has reached `end`, or tokio's clock has reached the timer's deadline. Latch it, so a wall clock set back afterwards does not reopen the connection. Keep polling the timer in `poll_read` alone, so that a write does not take over the waker of a waiting read.
- Leave `poll_shutdown` passing through.
- Update the module doc and the paragraph of `client-rust/README.md` that says how a connection ends.

ADR-0009 needs no change: the fix makes the Rust client do what it decides.

## Done when

- The new test fails before the fix and passes after it.
- Once the stream has ended on either clock, every read, write, and flush fails with `ConnectionReset`.
- `a_stream_carries_data_until_its_end_then_fails` and the other tests of `client-rust` pass under `flai test`.
- The module doc and `client-rust/README.md` say that a connection ends on whichever clock reaches the end first, for reads and writes alike.

## Notes
