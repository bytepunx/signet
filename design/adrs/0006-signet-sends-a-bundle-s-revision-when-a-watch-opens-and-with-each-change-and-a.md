---
id: ADR-0006
title: "signet sends a bundle's revision when a watch opens and with each change, and a client reports a change when the revision on reopening differs from the one it last saw"
status: accepted
date: 2026-12-09
supersedes: []
superseded_by: []
refines: [ADR-0004]
topics: [server, proto, client-go, client-typescript, client-python, client-rust, client-csharp, client-elixir]
---

# ADR-0006 signet sends a bundle's revision when a watch opens and with each change, and a client reports a change when the revision on reopening differs from the one it last saw

## Context

`WatchServiceBundle` sent only changes made while the stream was open, with no replay and no
first event (I-0048). A change made while a client waited to reopen a dropped watch was never
reported. ADR-0004 ends every watch at the client SVID's expiry, so that gap now opens once per
SVID lifetime on every watch. The plan and its alternatives are on TH-0095.

## Decision

signet sends a bundle's revision when a watch opens and with each change, and a client reports a
change when the revision on reopening differs from the one it last saw.

- The first message of a stream is `EVENT_TYPE_CURRENT`. Each `EVENT_TYPE_CHANGED` carries a
  revision too. The server subscribes to changes before it reads the first revision.
- The revision is opaque to clients. The server derives it from the database alone: the config
  document and the name, version, and creation time of each secret a fetch would return. It
  decrypts nothing and writes no audit entry beyond the one for the watch.
- A client remembers the last non-empty revision for the life of one watch. On `CURRENT` it
  signals a change only when it remembers a revision and the new one differs. On `CHANGED` it
  signals as before.
- A server that cannot read the revision when a watch opens ends the stream with an error, so
  the client opens it again. One that cannot read it for a change sends `CHANGED` without one.

## Consequences

- A change made while a watch was closed is reported when the watch reopens, whichever replica
  answers it. So is a secret that expired meanwhile, because a fetch would now differ.
- An open watch now gets a message and response headers at once. The clients' reconnect delay
  returns to its minimum at each successful open, not only at a change.
- Opening a watch now reads the config and the secret rows, and fails when the database cannot
  be read.
- A client that predates this ignores `CURRENT`. A server that predates it sends none, and a
  newer client then behaves as before.
- A client can signal twice for one change, as after a `CHANGED` with no revision. A signal
  asks for a restart, and the clients coalesce signals not yet acted on.
- A later change to how the revision is derived makes each open watch signal once when it
  reopens on the new server.
- Not covered: a change between a service's first fetch and the first open of its watch, and a
  caller that replaces its watch, which has nothing to compare.

## Alternatives considered

- The client fetches the bundle again and compares: every reconnect would decrypt every secret
  and write an audit entry, and each client would hold values to compare.
- The server sends `CHANGED` on every open: each service would restart whenever it started.
- The server queues changes per watcher and replays them: the queue would be lost with the
  replica and would need to know a watcher across connections.
