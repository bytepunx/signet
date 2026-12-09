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

Every client also ends its own connection when the server's certificate expires, as it does
for the SVID ([ADR-0009](../../design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md)).
The Go, Python, Rust, C#, and Elixir clients close the connection one second before the first
certificate of the server's chain expires, the trust anchor included, and make no handshake
with an SVID that is that close to expiry.

- A call or stream still on the connection ends with `UNAVAILABLE`. The Rust client gives
  `UNKNOWN` for a call cut in flight, and the Python client `CANCELLED` for a cut at its SVID's
  expiry.
- Nothing arrives on the connection after that time.
- The next call connects again with the server's current certificate. If that has expired
  too, the call fails with `UNAVAILABLE`.

### Changes made while a watch is closed

A change made while a bundle watch was closed is reported when the watch reopens. signet
sends the bundle's revision when a watch opens and with each change, and the client
libraries compare it across their own reconnects
([ADR-0006](../../design/adrs/0006-signet-sends-a-bundle-s-revision-when-a-watch-opens-and-with-each-change-and-a.md)).
A secret that expired meanwhile is reported too, because a fetch would now return a
different bundle. You do nothing.

A change made between your first fetch of the bundle and the first open of your watch is
reported when you hand the fetch's revision to the watch
([ADR-0011](../../design/adrs/0011-getservicebundle-returns-the-bundle-s-revision-and-a-caller-hands-it-to-the.md)).
`GetServiceBundle` returns the revision, and the watch starts from it. Pass it to the watch,
or to the restart wait, which hands it on:

| Client | How to pass the fetch's revision |
|--------|----------------------------------|
| Go | `signet.WithRevision(bundle.GetRevision())` after the other arguments of `WatchBundle` or `WaitForRestart` |
| TypeScript | `{ revision: bundle.revision }` in the options of `watchBundle` or `waitForRestart` |
| Python | `revision=bundle.revision`, a keyword argument of `watch_bundle` or `wait_for_restart` |
| Rust | `watch_bundle_from` or `wait_for_restart_from`, which take `bundle.revision` after the service name |
| C# | `revision: bundle.Revision`, the last argument of `WatchBundleAsync` or `WaitForRestartAsync` |
| Elixir | `revision: bundle.revision` in the options of `watch_bundle` or `wait_for_restart` |

These changes are still not reported:

- One made between two watches. A watch you start yourself has nothing to compare with,
  unless you hand it a revision. That includes a watch you start on a new channel.
- One made while a watch was closed, if the client library or signet predates the revision.
  A signet that predates it returns no revision from the fetch, and a watch started with an
  empty one signals nothing on its first open.

If your service must not miss these, also fetch the bundle on a timer and compare it with
the one you started with.
