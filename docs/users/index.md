---
title: Users guide
updated: 2026-12-08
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

To go on, connect again with a new SVID. SPIRE replaces an SVID about halfway through its
life.

| Client | What you do |
|--------|-------------|
| Go, Rust, C#, TypeScript | Nothing. A channel the client dialed connects again with the current SVID. |
| Python | Dial again with `dial_workload` before the SVID expires ([I-0045](../../design/issues/I-0045-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md)). |
| Elixir | Connect again with `Signet.Workload.connect` before the SVID expires ([I-0046](../../design/issues/I-0046-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md)). |

In Python and Elixir, replace the channel more often than every half SVID lifetime, and
start watches again on the new one. Until you do, calls on the old channel fail or wait,
and its watch reports nothing.

The Go, Python, Rust, C#, and Elixir clients do not yet close a connection when the
server's certificate expires ([I-0047](../../design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md)).

### Changes made while a watch is closed

A bundle watch is not told of a change made while it was closed
([I-0048](../../design/issues/I-0048-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md)). The client libraries reopen the watch by themselves and do not say that
they did. If your service must not miss a change, also fetch the bundle on a timer and
compare it with the one you started with.
