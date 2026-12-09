---
id: T-0263
type: task
nature: remediation
title: Add the bundle watch's opening event and revision to the schema, and record the decision
status: done
parent: S-0074
owner: alex
created: 2026-12-09T00:42:22Z
updated: 2026-12-09T01:12:43Z
transitions:
  - to: ready
    at: 2026-12-09T01:12:15Z
    by: agent-S-0074
  - to: in-progress
    at: 2026-12-09T01:12:15Z
    by: agent-S-0074
  - to: done
    at: 2026-12-09T01:12:43Z
    by: agent-S-0074
stream: S-0074
tags: [proto]
touches: [proto/proto/signet/v1/secrets.proto, design/adrs/README.md, design/adrs/0006-signet-sends-a-bundle-s-revision-when-a-watch-opens-and-with-each-change-and-a.md, design/system/overview.md]
usage:
  source: log
  seconds: 28
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 9
      output: 3184
      cache_read: 912660
      cache_write: 14994
      cost: 0.1758
---
# T-0263 Add the bundle watch's opening event and revision to the schema, and record the decision

## Work

Check the plan's thread on S-0074 for the operator's answer on the solution, then record it in a new ADR and change `proto/proto/signet/v1/secrets.proto`.

Proposed:

- `WatchServiceBundleResponse.EventType` gains `EVENT_TYPE_CURRENT = 2`, sent once when a watch opens.
- `WatchServiceBundleResponse` gains `string revision = 4`, an opaque identifier of the bundle's content. It is set on `CURRENT` and on `CHANGED`.
- The comment on `rpc WatchServiceBundle` no longer says that no initial event is sent.
- The client rule, which all six client tasks follow: remember the last non-empty revision received. On `CURRENT`, signal a change only when a revision is remembered and the new one differs. On `CHANGED`, signal as before.

Do not send `CHANGED` on open: every client forwards it, so each service would restart at each start.

Waits for nothing. The server task and the client tasks wait for it, since each generates its stubs from this file.

## Done when

- The ADR is accepted and listed in `design/adrs/README.md`.
- The proto tier of `flai test` passes on the changed file, its breaking-change check included.

## Notes
