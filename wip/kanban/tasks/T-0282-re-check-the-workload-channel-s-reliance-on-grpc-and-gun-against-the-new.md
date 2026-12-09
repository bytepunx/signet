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
