---
id: D-0040
title: "The Elixir client's tests wait 5 s for a message, set in `test_helper.exs`, so no `assert_receive` gives a shorter timeout of its own"
kind: cause
sources: [I-0015, S-0039]
topics: [elixir, client-elixir, testing]
paths: [client-elixir/test/test_helper.exs, client-elixir/test/signet/restart/lock_test.exs, client-elixir/test/signet/restart_test.exs, client-elixir/test/support/fake_restart_streams.ex]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0072]
---

# D-0040 The Elixir client's tests wait 5 s for a message, set in `test_helper.exs`, so no `assert_receive` gives a shorter timeout of its own

I-0015: close-outs stopped at the test tier on the restart tests while the host was loaded. They waited under ExUnit's default 100 ms `assert_receive` timeout, which the fake lock stream overran before it opened. The code under test promises no such deadline.

S-0039 set `assert_receive_timeout` to 5 s for all tests, because `restart_test.exs` and `watcher_test.exs` failed under load the same way. It removed the shorter per-assertion timeouts and widened the debounce and polling margins. A passing assertion still returns as soon as its message arrives.

To reproduce such a flake, run the tests under a 0.3 CPU limit: the old tests failed 12 of 29 runs, the fixed ones 0 of 26. A fake stream that opens after 300 ms reproduces it without load.

Source: S-0039 (`wip/archive/agents/S-0039.md`, Decisions) and I-0015, Remediation.
