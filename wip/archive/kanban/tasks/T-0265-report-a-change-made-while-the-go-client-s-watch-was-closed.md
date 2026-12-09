---
id: T-0265
type: task
nature: remediation
title: Report a change made while the Go client's watch was closed
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:43:07Z
updated: 2026-12-09T01:19:09Z
transitions:
  - to: ready
    at: 2026-12-09T01:13:17Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:13:18Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:19:09Z
    by: agent-S-0074
stream: S-0074
tags: [client-go]
touches: [client-go/restart.go, client-go/restart_test.go, client-go/gen/signet/v1/secrets.pb.go, client-go/gen/signet/v1/secrets_grpc.pb.go, client-go/README.md]
after: [T-0263]
usage:
  source: log
  seconds: 351
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 8
      output: 3128
      cache_read: 896821
      cache_write: 14734
      cost: 0.1728
---
# T-0265 Report a change made while the Go client's watch was closed

## Work

Regenerate the stubs and apply the client rule of T-0263 in `watchLoop`. The remembered revision lives across reconnects of one watch. Say in the README that a change made while the watch was closed is signalled when it reopens, and that an older server sends no revision.

Waits for T-0263: the stubs and the rule come from it.

## Done when

- A test drops the watch, reopens it with another revision, and gets one change signal.
- Tests get no signal for the first `CURRENT`, none for a reopen with the same revision, and none for a reconnect after a `CHANGED` that already carried that revision.
- `flai test` passes on the paths changed.

## Notes
