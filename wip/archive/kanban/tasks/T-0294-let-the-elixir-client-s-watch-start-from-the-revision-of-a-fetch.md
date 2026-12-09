---
id: T-0294
type: task
nature: remediation
title: Let the Elixir client's watch start from the revision of a fetch
status: done
parent: S-0077
owner: alex
created: 2026-12-09T04:41:57Z
updated: 2026-12-09T05:24:08Z
transitions:
  - to: ready
    at: 2026-12-09T05:17:46Z
    by: agent-S-0077
  - to: in-progress
    at: 2026-12-09T05:17:46Z
    by: agent-S-0077
  - to: done
    at: 2026-12-09T05:24:08Z
    by: agent-S-0077
stream: S-0077
tags: [client-elixir]
touches: [client-elixir/lib/signet/restart.ex, client-elixir/lib/signet/restart/watcher.ex, client-elixir/test/signet/restart/watcher_test.exs, client-elixir/test/signet/restart_test.exs, client-elixir/README.md, client-elixir/examples/restart_on_change.exs]
after: [T-0284]
usage:
  source: log
  seconds: 382
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 2112
      cache_read: 574337
      cache_write: 14074
      cost: 0.1221
---
# T-0294 Let the Elixir client's watch start from the revision of a fetch

## Work

Regenerate `client-elixir/lib/gen/signet/v1/secrets.pb.ex` from the schema of T-0284.

Add a `:revision` option to `Signet.Restart.Watcher`, and let `watch_bundle/4` and `wait_for_restart/6` pass it on: `wait_for_restart/6` takes it in the list of options it already hands the watcher. The watcher starts its remembered revision from it, so the first `CURRENT` signals when it differs; no option, or an empty one, behaves as today. Document the option in the module docs. Update the example to pass the fetched bundle's `revision`. In the README, replace the case of a change between the fetch and the first open of the watch with how to hand the revision over, and say that an older signet returns none.

Waits for T-0284: the stubs and the rule come from it.

## Done when

- A test seeds the watcher with revision A, gets a first `CURRENT` of B, and gets one change message.
- A test seeds A, gets `CURRENT` of A, and gets none. A watcher with no option signals nothing on its first `CURRENT`, as before.
- A test of `wait_for_restart/6` passes the option on to its watcher.
- `flai test` passes on the paths changed.

## Notes
