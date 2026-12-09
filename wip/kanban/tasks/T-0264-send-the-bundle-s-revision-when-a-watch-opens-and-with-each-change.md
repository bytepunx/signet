---
id: T-0264
type: task
nature: remediation
title: Send the bundle's revision when a watch opens and with each change
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:43:04Z
updated: 2026-12-09T01:19:08Z
transitions:
  - to: ready
    at: 2026-12-09T01:13:16Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:13:17Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:19:08Z
    by: agent-S-0074
stream: S-0074
tags: [server]
touches: [server/gen/signet/v1/secrets.pb.go, server/gen/signet/v1/secrets_grpc.pb.go, server/internal/api/secrets.go, server/internal/api/revision.go, server/internal/api/revision_test.go, server/internal/api/secrets_test.go, server/internal/server/expiry_test.go]
after: [T-0263]
usage:
  source: log
  seconds: 351
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 4654
      cache_read: 1334083
      cache_write: 21918
      cost: 0.257
---
# T-0264 Send the bundle's revision when a watch opens and with each change

## Work

Regenerate the server's stubs. In `WatchServiceBundle`, subscribe first, then read the revision and send `EVENT_TYPE_CURRENT`, so a change between the two is not lost. `WatchSecret` already does it in that order. Send the revision with each `CHANGED` too.

Compute the revision without decrypting anything: a hash over the config content and, for each secret `FetchServiceSecrets` returns, its name, version, and creation time.

- It is the same on every replica, since it comes from the database alone.
- It changes when a secret or config is deleted and made again, although the version starts over.
- It does not change on a KEK rotation or an unchanged resync.
- It does change when a secret expires, because the bundle a fetch returns changes then.

When the revision cannot be read at the open, end the stream with an error, so the client tries again. When it cannot be read for a change, send `CHANGED` with no revision.

`secrets_test.go` and `expiry_test.go` read the first message as a change; update them.

Waits for T-0263: the stubs come from the schema it changes.

## Done when

- A test changes a bundle while no watch is open, and the next watch's `CURRENT` carries another revision than the one before.
- A test covers an unchanged bundle: two watches get the same revision.
- `flai test` passes on the paths changed.

## Notes
