---
id: T-0280
type: task
nature: remediation
title: Move the locked cowlib, grpc, and grpc_core to releases that fix the two advisories, or record why the paths are unreachable
status: cancelled
parent: S-0078
owner: alex
created: 2026-12-09T04:41:17Z
updated: 2026-12-09T09:27:50Z
transitions:
  - to: cancelled
    at: 2026-12-09T09:27:50Z
    by: alex
stream: S-0078
tags: [client-elixir]
touches: [client-elixir/mix.lock, client-elixir/mix.exs]
---
# T-0280 Move the locked cowlib, grpc, and grpc_core to releases that fix the two advisories, or record why the paths are unreachable

## Work

Settle what I-0054 left open: which release fixes CVE-2026-113431 (cowlib, HPACK amplification) and CVE-2026-121808 (grpc_core, Erlpack codec), and move the lock there.

- Run `scripts/test-client-elixir.sh mix hex.audit` and write its output in this task's Notes as the before. Read each advisory's text for the fixed release.
- Run `scripts/test-client-elixir.sh mix deps.update cowlib grpc grpc_core`, which stays inside `grpc ~> 1.0.5` and `gun ~> 2.4.0` and changes only `client-elixir/mix.lock`. Run the audit again.
- If the fix is only in `grpc` 1.1.0, or needs a `gun` newer than `~> 2.4.0` allows, widen the constraint in `client-elixir/mix.exs` with a comment saying why, and update again.
- Run the suite with `flai test client-elixir/mix.lock`. A release can change what `design/tech/grpc-elixir.md` § "What the workload channel relies on" lists; recheck each row against the new source and fix the code only where a test fails, adding the files to this task's touches. If the upgrade breaks more than a few files, stop and ask on the story's thread, since that is a story of its own.
- If no release fixes an advisory, change nothing for it. Write in the Notes what reaches the code: the client sends the Protobuf codec, never Erlpack, and cowlib's HTTP/2 machine runs on frames the server sends, which here is signet or the SPIRE agent over a Unix socket.

The documents wait for this task because they state its result.

## Done when

- `mix hex.audit` is run before and after, with both outputs in the Notes.
- The lock names a release that fixes each advisory that has a fix, and the Notes name each advisory that has none, with the reason its path is unreachable.
- `flai test client-elixir/mix.lock` passes on the new lock.
- `flai check --strict` passes.

## Notes
- 2026-12-09T09:27:50Z: moved to cancelled: S-0078 cancelled: duplicate work of S-0076
