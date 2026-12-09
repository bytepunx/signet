---
id: T-0291
type: task
nature: remediation
title: Let the Python client's watch start from the revision of a fetch
status: done
parent: S-0077
owner: alex
created: 2026-12-09T04:41:46Z
updated: 2026-12-09T05:24:06Z
transitions:
  - to: ready
    at: 2026-12-09T05:17:46Z
    by: agent-S-0077
  - to: in-progress
    at: 2026-12-09T05:17:46Z
    by: agent-S-0077
  - to: done
    at: 2026-12-09T05:24:06Z
    by: agent-S-0077
stream: S-0077
tags: [client-python]
touches: [client-python/src/signet_client/restart.py, client-python/tests/test_watch.py, client-python/tests/test_wait_for_restart.py, client-python/README.md, client-python/examples/restart_on_change/main.py, client-python/examples/echo/main.py]
after: [T-0284]
usage:
  source: log
  seconds: 380
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 11
      output: 2226
      cache_read: 605373
      cache_write: 14835
      cost: 0.1287
---
# T-0291 Let the Python client's watch start from the revision of a fetch

## Work

Add a keyword argument `revision=""` to `watch_bundle` and to `wait_for_restart`, after the existing ones, and give it to `_watch_loop` as the starting value of its remembered revision. The first `CURRENT` then signals when it differs; an empty revision behaves as today. Update both examples to pass `bundle.revision`. In the README, replace the case of a change between the fetch and the first open of the watch with how to hand the revision over, and say that an older signet returns none. The Python stubs are generated at build time from the schema of T-0284; nothing is committed for them.

Waits for T-0284: the schema and the rule come from it.

## Done when

- A test seeds the watch with revision A, gets a first `CURRENT` of B, and gets one change signal.
- A test seeds A, gets `CURRENT` of A, and gets none. A watch with no argument signals nothing on its first `CURRENT`, as before.
- A test of `wait_for_restart` passes the revision on to its watch.
- `flai test` passes on the paths changed.

## Notes
