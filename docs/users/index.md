---
title: Users guide
updated: 2026-12-09
status: active
---

# signet for users

Start here.

| Guide | What it covers |
|-------|----------------|
| [elixir-client.md](elixir-client.md) | Reading secrets from an Elixir or Erlang service over SPIFFE mTLS, and admin access with a token |

## When your SVID expires

signet closes a workload connection when the client certificate on it expires. There is no
grace period ([ADR-0004](../../design/adrs/0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md)). The expiry is that of the SVID, or of a CA above it if
that one is earlier.

- Every call and stream still open fails with `UNAVAILABLE`.
- A call cut off this way may or may not have been carried out. Check before repeating a
  write.
- A restart lock held on the connection is released. Take it again if you still need it. A
  replica still waiting for the lock gets an error, and must ask again.
- The Python client closes the connection itself one second before the expiry, so there
  calls and streams end with `CANCELLED`.

To go on, a client needs a connection made with a new SVID. SPIRE replaces an SVID about
halfway through its life, and every client below does this itself.

| Client | What you do |
|--------|-------------|
| Go, Python, Rust, C#, TypeScript | Nothing. A channel the client dialed connects again with the current SVID. |
| Elixir | Nothing. A channel from `Signet.Workload.connect` opens a connection for each new SVID ([SVID rotation](../../client-elixir/README.md#svid-rotation)). |

The Go, Python, Rust, C#, and Elixir clients do not yet close a connection when the
server's certificate expires ([I-0047](../../design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md)).

### Changes made while a watch is closed

A change made while a bundle watch was closed is reported when the watch reopens. signet
sends the bundle's revision when a watch opens and with each change, and the client
libraries compare it across their own reconnects
([ADR-0006](../../design/adrs/0006-signet-sends-a-bundle-s-revision-when-a-watch-opens-and-with-each-change-and-a.md)).
A secret that expired meanwhile is reported too, because a fetch would now return a
different bundle. You do nothing.

These changes are still not reported:

- One made between your first fetch of the bundle and the first open of your watch
  ([I-0052](../../design/issues/I-0052-a-bundle-change-made-between-a-service-s-first-fetch-and-the-first-open-of-its.md)).
- One made between two watches. A watch you start yourself has nothing to compare with.
  That includes the watch you start on a new channel in Python and Elixir.
- One made while a watch was closed, if the client library or signet predates the revision.

If your service must not miss these, also fetch the bundle on a timer and compare it with
the one you started with.
