---
id: T-0140
type: task
nature: feature
title: Raise ExUnit's receive timeout so the lock tests stop failing under a loaded host, with a stress run that reproduced it
status: done
parent: S-0039
owner: alex
created: 2026-12-06T21:36:42Z
updated: 2026-12-06T22:08:59Z
transitions:
  - to: ready
    at: 2026-12-06T21:36:47Z
    by: alex
  - to: in-progress
    at: 2026-12-06T21:38:03Z
    by: agent-S-0039
  - to: done
    at: 2026-12-06T22:08:59Z
    by: agent-S-0039
stream: S-0039
tags: []
touches: [client-elixir/test/test_helper.exs, client-elixir/test/signet/restart/lock_test.exs, client-elixir/test/signet/restart_test.exs, client-elixir/test/support/fake_restart_streams.ex]
usage:
  source: log
  seconds: 1856
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 32
      output: 6637
      cache_read: 2365471
      cache_write: 39581
      cost: 0.4497
---
# T-0140 Raise ExUnit's receive timeout so the lock tests stop failing under a loaded host, with a stress run that reproduced it

## Work

Every recorded failure of I-0015 is `acquired/2`, whose `assert_receive` waits ExUnit's default 100 ms for the fake lock stream to open. A loaded host can take longer.

- Reproduce it: run the behaviour tier repeatedly with the container short of CPU.
- Add a test that fails without the fix: a fake lock stream that opens later than 100 ms.
- Raise `assert_receive_timeout` in `test_helper.exs`.
- Drop the shorter explicit receive timeouts and polling budgets that carry the same assumption in the restart tests.

First layer: waits for nothing.

## Done when

- The new test fails without the raised timeout and passes with it.
- The stress run fails before the change and passes after it.
- `flai test` on the changed paths passes.

## Notes
