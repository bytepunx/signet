---
id: ADR-0011
title: "GetServiceBundle returns the bundle's revision, and a caller hands it to the watch it starts, so a change made after the fetch is reported on the watch's first open"
status: accepted
date: 2026-12-09
supersedes: []
superseded_by: []
refines: [ADR-0004, ADR-0006]
topics: [server, proto, client-go, client-typescript, client-python, client-rust, client-csharp, client-elixir]
---

# ADR-0011 GetServiceBundle returns the bundle's revision, and a caller hands it to the watch it starts, so a change made after the fetch is reported on the watch's first open

## Context

ADR-0006 has a client report a change when a watch reopens with a revision that differs from the
one it last saw. A watch that was never open has none, so a change made between a service's
first `GetServiceBundle` and the first open of its watch was never reported (I-0052). ADR-0004
ends every connection at the SVID's expiry, but a service's first fetch and first watch still
open one after the other, with a gap between them.

## Decision

`GetServiceBundle` returns the bundle's revision, and a caller hands it to the watch it starts,
which treats it as the last revision it saw.

- `GetServiceBundleResponse.revision` is the same opaque revision as the watch's. The server
  computes it with the same function, from the config document and the secret rows the fetch
  already read. It reads nothing again, decrypts nothing more, and writes no audit entry.
- A watch started with a revision remembers it as the last one seen. Its first
  `EVENT_TYPE_CURRENT` signals a change when its revision differs, as ADR-0006 has it for a
  reopened watch.
- A watch started with no revision, or an empty one, signals nothing on its first
  `EVENT_TYPE_CURRENT`, as before.
- Each client takes the revision as an optional argument, so no existing caller changes.
- A server that cannot compute the revision leaves it empty, and the fetch still succeeds.

## Consequences

- A change made after the fetch read the bundle is reported when the watch first opens,
  whichever replica answers it. The watch protocol does not change.
- A caller must pass the revision on. One that does not keeps the gap.
- A server that predates this returns none, and a client then behaves as before. So does a
  client that predates it.
- Not covered: a caller that replaces its watch with none to hand over.

## Alternatives considered

- The client sends the revision in `WatchServiceBundleRequest` and the server answers `CHANGED`
  on open: a second place compares revisions, and the request and the server's open path change.
- The client fetches the bundle again to compare: each comparison decrypts every secret and
  writes an audit entry, and the client holds the values to compare.
