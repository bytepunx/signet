---
id: T-0270
type: task
nature: remediation
title: Report a change made while the Elixir client's watch was closed
status: backlog
parent: S-0074
owner: alex
created: 2026-12-09T00:43:20Z
updated: 2026-12-09T00:43:20Z
transitions: []
stream: S-0074
tags: [client-elixir]
touches: [client-elixir/lib/signet/restart/watcher.ex, client-elixir/lib/signet/restart/streams.ex, client-elixir/test/signet/restart/watcher_test.exs, client-elixir/test/support/fake_restart_streams.ex, client-elixir/README.md]
after: [T-0263]
---
# T-0270 Report a change made while the Elixir client's watch was closed

## Work

Apply the client rule of T-0263 in `Signet.Restart.Watcher`. The remembered revision lives across reconnects of one watcher. The stubs are not committed; the test script generates them.

A watcher the caller starts again on a new connection is a new watcher with nothing to compare (I-0046). Say so in the README.

Waits for T-0263: the stubs and the rule come from it.

## Done when

- A test drops the watch, reopens it with another revision, and gets one change message.
- Tests get no message for the first `CURRENT`, none for a reopen with the same revision, and none for a reconnect after a `CHANGED` that already carried that revision.
- `flai test` passes on the paths changed.

## Notes
