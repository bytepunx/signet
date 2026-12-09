---
id: I-0048
title: A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry
class: defect
status: closed
count: 1
first_reported: 2026-12-08T03:23:55Z
last_reported: 2026-12-08T03:23:55Z
updated: 2026-12-09T01:27:12Z
---

# I-0048 A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry

## Description
A bundle change made while a watch stream is reconnecting is never reported, and signet now ends every watch at the client SVID's expiry

## Instances

### 2026-12-08T03:23:55Z
Story: S-0063.
Found by S-0063's check of the clients (T-0219), reading code; not run. WatchServiceBundle (server/internal/api/secrets.go) subscribes and sends only later changes, with no replay or first event. The clients sleep before reopening a dropped watch, 1s doubling to 30s, and reset the backoff only on a received event (read in client-go/restart.go and client-typescript/src/restart.ts), so a quiet service's backoff climbs with each drop. A change in that window restarts nothing. This could already happen on a network fault; with ADR-0004 it can happen once per SVID lifetime on every watch. A fix could have the client fetch the bundle again and compare when it reopens, or the server send an event when a watch opens.

## Remediation

Story S-0074 remediates this issue, created from it at 2026-12-09T00:36:54Z.
Closed 2026-12-09T01:27:12Z: S-0074 (ADR-0006): signet sends the bundle's revision when a watch opens and with each change, and each client reports a change when the revision on reopening differs from the one it last saw. Still not reported: a change between a service's first fetch and the first open of its watch (I-0052); a change between two watches the caller starts itself, as when a Python or Elixir caller replaces its channel; and a client or server that predates the revision.
