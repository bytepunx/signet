---
id: T-0267
type: task
nature: remediation
title: Report a change made while the Python client's watch was closed
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:43:12Z
updated: 2026-12-09T01:19:10Z
transitions:
  - to: ready
    at: 2026-12-09T01:13:19Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:13:19Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:19:10Z
    by: agent-S-0074
stream: S-0074
tags: [client-python]
touches: [client-python/src/signet_client/restart.py, client-python/tests/test_watch.py, client-python/tests/fakes.py, client-python/tests/test_grpc_adapters.py, client-python/README.md]
after: [T-0263]
usage:
  source: log
  seconds: 351
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 15
      output: 5425
      cache_read: 1555211
      cache_write: 25551
      cost: 0.2997
---
# T-0267 Report a change made while the Python client's watch was closed

## Work

Apply the client rule of T-0263 in `_watch_loop`. The remembered revision lives across reconnects of one watch. The stubs are not committed; the test script generates them.

A watch the caller starts again on a new channel is a new watch with nothing to compare (I-0045). Say so in the README.

Waits for T-0263: the stubs and the rule come from it.

## Done when

- A test drops the watch, reopens it with another revision, and gets one change signal.
- Tests get no signal for the first `CURRENT`, none for a reopen with the same revision, and none for a reconnect after a `CHANGED` that already carried that revision.
- `flai test` passes on the paths changed.

## Notes
