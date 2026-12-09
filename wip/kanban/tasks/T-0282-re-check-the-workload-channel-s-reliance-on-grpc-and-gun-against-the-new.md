---
id: T-0282
type: task
nature: remediation
title: Re-check the workload channel's reliance on grpc and gun against the new releases
status: done
parent: S-0076
owner: alex
created: 2026-12-09T04:41:22Z
updated: 2026-12-09T05:27:17Z
transitions:
  - to: ready
    at: 2026-12-09T05:18:16Z
    by: agent-S-0076
  - to: in-progress
    at: 2026-12-09T05:18:16Z
    by: agent-S-0076
  - to: done
    at: 2026-12-09T05:27:17Z
    by: agent-S-0076
stream: S-0076
tags: [client-elixir]
touches: [client-elixir/lib/signet/workload/connection.ex, client-elixir/lib/signet/workload/rotation.ex, client-elixir/test/support/fake_signet_server.ex]
after: [T-0279]
usage:
  source: log
  seconds: 541
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 60
      output: 12991
      cache_read: 4588425
      cache_write: 82240
      cost: 0.9178
---
# T-0282 Re-check the workload channel's reliance on grpc and gun against the new releases

## Work

Waits for T-0279, which writes the new `mix.lock`. `design/tech/grpc-elixir.md` lists ten behaviours of `grpc` and `gun` that `Signet.Workload.Connection` rests on, and says to check each when either is upgraded. Run the whole suite with `scripts/test-client-elixir.sh`: `client-elixir/test/signet/workload/connection_test.exs` uses real handshakes. Then read the changes from `gun` 2.4.1 to 2.7 and `grpc` 1.0.5 to 1.1.0 where they bear on a row of that table (the connection process state holding `gun_pid`, `adapter_payload.conn_pid`, the `:connection_error:` and `:stream_error:` messages, `retry: 0`, the supervisor a dial runs in) and settle each row as still true or changed. Change `connection.ex` only where a row changed or a test fails, and add a test in `connection_test.exs` for any row the suite did not cover and that changed. Write the verdict on each row in the task's Notes, for the docs task to copy.

## Done when

- `scripts/test-client-elixir.sh` passes with `mix.lock` from T-0279, compiled with warnings as errors.
- Each of the ten rows of the reliance table has a verdict in the task's Notes: unchanged, or changed with the code or test that follows it.
- `client-elixir/lib/signet/workload/connection.ex` is unchanged when every row held.

## Notes

Verdicts on the reliance table, with grpc 1.1.0, grpc_core 1.1.0, gun 2.7.0, cowlib 2.23.0. Suite: 121 tests, 0 failures (`scripts/test-client-elixir.sh`).

1. Calls and stream operations go through `stream.channel.adapter`: unchanged (the connection tests with real handshakes pass).
2. `adapter_payload.conn_pid` must be a live pid, else the call falls back to the caller's channel: unchanged (`GRPC.Stub` still has `fallback_channel/1`).
3. `ref: nil` is not shared, a `ref` is: unchanged (`ConnectionProcess.start_link/2` names the process only when `channel.ref` is set).
4. The connection process keeps `gun_pid` in its state, read with `:sys.get_state/1`: unchanged.
5. Killing the connection process fails the streams on it: unchanged (the response processes are still linked to it; the expiry and disconnect tests pass).
6. gun whose owner dies holds the socket, so `:gun.close/1` is called too: unchanged (the tests that wait for the server to see the close pass).
7. How a lost connection surfaces: CHANGED. grpc 1.1 reports a lost connection as UNAVAILABLE `connection_error: ...` itself, and a stream whose connection went away as INTERNAL `stream_error: ...`, both without the leading colon the old messages had. `Connection.lost?/2` matched `:stream_error: ` and so left a dropped stream INTERNAL (the test "a stream whose connection the server drops ends UNAVAILABLE" failed). Fixed in `connection.ex`: it matches `stream_error: ` with INTERNAL only, and the `:connection_error: ` clause is gone.
8. With `retry: 0` a failed dial returns at once and a dropped connection ends the Gun process: unchanged.
9. A dial runs inside `GRPC.Client.Supervisor`, so one that waits delays every other connect: CHANGED. grpc 1.1 runs the handshake after `init/1` and `connect/2` waits for it outside the supervisor, so a slow host no longer holds up other connects. The comment in `rotation.ex` that gave the supervisor as a reason for `retry: 0` is removed; a dial still makes one attempt.
10. The client connection process is restarted if it crashes and calls the adapter's `connect/2` again: unchanged (`assert_restarted` passes).

Not a row, but the first failures: cowlib 2.22 and later return a data frame from `:cow_http2.parse/1` as a 5-tuple, `{:data, id, fin, data, length}`. `client-elixir/test/support/fake_signet_server.ex` matched the 4-tuple, so the fake never answered a call (7 of the 8 failures). Fixed there.
