---
id: T-0306
type: task
nature: remediation
title: Confirm with mix hex.audit that S-0076's upgrade removed both advisories, and record the run
status: cancelled
parent: S-0085
owner: alex
created: 2026-12-10T20:37:53Z
updated: 2026-12-10T20:40:29Z
transitions:
  - to: cancelled
    at: 2026-12-10T20:40:29Z
    by: alex
stream: S-0085
tags: [client-elixir]
touches: [design/tech/grpc-elixir.md]
---
# T-0306 Confirm with mix hex.audit that S-0076's upgrade removed both advisories, and record the run

## Work

S-0076 already moved the pins that I-0054 names. Confirm that on the story's branch, and change no dependency.

- Run `scripts/test-client-elixir.sh mix hex.audit` and keep its output.
- Check that `client-elixir/mix.lock` locks `cowlib` 2.22.0 or later and `grpc_core` 1.1.0 or later, and that `client-elixir/mix.exs` still floors `cowlib` at 2.22.0 and requires `grpc ~> 1.1.0`.
- Check that `design/tech/grpc-elixir.md`, under Known advisory, records EEF-CVE-2026-113431 and EEF-CVE-2026-121808 and the release that fixed each.
- Set the date of the audit run in that section, and the file's `updated`, to the day of this run.

No test is added. The cause is an advisory on a locked version, which changes daily and needs the network. The constraints in `mix.exs` are the guard S-0076 left.

If the audit reports an advisory, it is not one of these two unless the lock went back. Record a new one with `flai issue new` and ask on a thread on the story whether this story takes it on.

## Done when

- This task's Notes hold the audit's output and the locked versions of `cowlib`, `grpc`, and `grpc_core`.
- `design/tech/grpc-elixir.md` records both advisories and gives the date of this run.

## Notes
- 2026-12-10T20:40:29Z: moved to cancelled: S-0085 cancelled: S-0076 already fixed I-0054
