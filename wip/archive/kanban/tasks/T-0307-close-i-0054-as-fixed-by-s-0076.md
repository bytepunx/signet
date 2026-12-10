---
id: T-0307
type: task
nature: remediation
title: Close I-0054 as fixed by S-0076
status: cancelled
parent: S-0085
owner: alex
created: 2026-12-10T20:37:57Z
updated: 2026-12-10T20:40:29Z
transitions:
  - to: cancelled
    at: 2026-12-10T20:40:29Z
    by: alex
stream: S-0085
tags: [client-elixir]
touches: [design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md, design/issues/summary.md]
after: [T-0306]
---
# T-0307 Close I-0054 as fixed by S-0076

## Work

It waits for T-0306, whose audit run is the evidence that the cause no longer occurs.

Run `flai issue close I-0054 --reason` in the story's worktree. The reason says that S-0076 fixed it as I-0057, a duplicate of this issue: `grpc` and `grpc_core` 1.1.0, `gun` 2.7.0, and `cowlib` 2.23.0 are locked, `cowlib` is floored at 2.22.0 in `client-elixir/mix.exs`, and `design/tech/grpc-elixir.md` records the advisories. It gives the date of T-0306's audit run.

## Done when

- I-0054's status is `closed`, with that reason.
- `design/issues/summary.md` no longer lists it as open.
- Both of the story's criteria are ticked.

## Notes
- 2026-12-10T20:40:29Z: moved to cancelled: S-0085 cancelled: S-0076 already fixed I-0054
