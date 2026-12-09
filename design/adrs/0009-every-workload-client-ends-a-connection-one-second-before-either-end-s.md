---
id: ADR-0009
title: "Every workload client ends a connection one second before either end's certificate expires and makes no handshake with an expired SVID"
status: accepted
date: 2026-12-09
supersedes: []
superseded_by: []
refines: [ADR-0003, ADR-0007, ADR-0008]
topics: [client-go, client-python, client-rust, client-csharp, client-elixir, spiffe, security]
---

# ADR-0009 Every workload client ends a connection one second before either end's certificate expires and makes no handshake with an expired SVID

## Context

[ADR-0003](0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md)
settled for the TypeScript client that a workload connection carries nothing once either
end's certificate has expired, and that no handshake is made with an expired SVID.
[ADR-0004](0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md)
made signet's server do the same for the client's certificate. The Python and Elixir
clients followed ADR-0003 for their own SVID
([ADR-0007](0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md),
[ADR-0008](0008-a-dialed-elixir-workload-channel-holds-one-connection-per-svid-under-a-grpc.md))
and left the server's certificate to I-0047. The Go, Rust, and C# clients watch neither
end. The operator ruled on TH-0061 that an expired certificate is an attack vector, never
something to rely on. ADR-0003 and ADR-0004 leave open, for these clients, the margin, the
error a call fails with, and how a library gives the client the server's certificate on one
connection and a way to end that connection alone.

## Decision

Each workload client applies ADR-0003's rule to both ends. A connection ends at the
earlier of the client SVID's expiry and the expiry of the server's verified chain, less one
second, and no handshake is made with an expired SVID.

- The server's expiry is that of the first certificate of its verified chain to expire,
  from its leaf up to and including the trust anchor, as ADR-0004 counts the client's. A
  library that does not hand over the anchor (Rust, Elixir) gets it from the trust bundle:
  the bundle certificate that issued the topmost certificate presented, the one that
  expires last if several did.
- The margin is one second, as in ADR-0003, ADR-0007, and ADR-0008. A timer closes the
  connection, and each read and write also checks the wall clock, for a host that was
  suspended or whose clock was set forward. A message arriving after the expiry is not
  delivered, and none is sent. Elixir and Python also look at the clock at least once a
  second, as ADR-0007 and ADR-0008 do.
- The bound is on the connection, not on each call. It is set from the handshake that made
  the connection, so a reconnect takes the SVID and the server's certificate current then. A
  connection whose handshake would end it already, or fails verification because the
  server's certificate has expired, is refused: the call fails and no message crosses.
- Calls still on the connection at the end fail with `UNAVAILABLE` where the library allows.
  A call that cannot be sent because no connection can be made fails the same way. Each
  client's test makes a real TLS handshake against a server whose certificate expires
  within seconds, holds a stream across the expiry, and calls again afterwards.
- Admin connections do not change: they take a bearer token and no SVID.

Each mechanism below was checked against the library by a probe or its source, which the
client's task repeats as its test.

- **Go** (go-spiffe 2.8.1 over grpc-go 1.81.1). The client wraps
  `grpccredentials.MTLSClientCredentials` as the server's `expiringCredentials` does. Each
  `ClientHandshake` builds its own `MTLSClientCredentials` whose authorizer wraps the real
  one and keeps the verified chains it is given, which include the trust anchor
  (`VerifiedChains` of the TLS state is empty, as go-spiffe sets `InsecureSkipVerify`). It
  refuses when the source's SVID has expired, and returns the connection wrapped with a
  timer that closes the raw connection and a clock check on Read and Write. Calls end with
  `UNAVAILABLE` ("error reading from server"), and a handshake that fails because the
  server's certificate expired gives `UNAVAILABLE` too.
- **Rust** (tonic 0.14, rustls 0.23, tokio-rustls 0.26). `SpiffeConnector` returns a stream
  of its own around `TokioIo<TlsStream<TcpStream>>` (`hyper::rt::Read`, `hyper::rt::Write`,
  and `hyper_util`'s `Connection`). After the handshake it reads the chain presented, with
  `TlsStream::get_ref().1.peer_certificates()`, parses `notAfter` of each certificate and of
  the anchor from the bundle, and sets the deadline. Its `poll_read` polls a `tokio` sleep,
  so the timer wakes the connection, and fails with an `io::Error` after it. tonic's
  channel reconnects through the connector for the next call. A connector that refuses
  gives `UNAVAILABLE` (tonic maps a connect error). A call or stream cut in flight gives
  `UNKNOWN` ("h2 protocol error: error reading a body from connection"): tonic 0.14.9 maps
  an `h2` error with no HTTP/2 reason to it, and `dial_workload` returns a plain `Channel`.
  The client keeps that type and documents the code.
- **C#** (Grpc.Net.Client 2.71 over `SocketsHttpHandler`, Spiffe 0.0.3). A
  `ConnectCallback` makes the TCP connection and does the TLS itself, in a fresh
  `SslStream` with options from `SpiffeSslConfig.GetMtlsClientOptions` (so the current SVID
  goes out) and ALPN `h2`, and returns a stream that closes at the deadline. The channel is
  made for an `http://` address, so that the handler layers no TLS of its own: with
  `https://` it did, and the handshake failed. The chain the library's validation callback
  receives holds the leaf alone (`PartialChain`), so the callback, once the library's own
  check passes, builds an `X509Chain` with `CustomRootTrust` over the bundle's authorities
  and the presented certificates, and takes the first `NotAfter` of its elements, the
  anchor included. A handshake that fails is rethrown as `IOException`, which Grpc.Net.Client
  turns into `UNAVAILABLE`; the bare `AuthenticationException` became `INTERNAL`. A call cut
  in flight gives `UNAVAILABLE`. signet's server, grpc-go, does not check the request's
  `:scheme`; Kestrel does, unless `KestrelServerOptions.AllowAlternateSchemes` is set,
  which a test server needs.
- **Python** (grpcio 1.83.1). grpc-python shows a client no peer certificate: `auth_context`
  and `peer()` exist on a server's context only, `grpc.Call` has neither, and the
  experimental module offers a signer for the client's own key. The channel instead dials
  an in-process relay: a Unix socket in a directory made by `tempfile.mkdtemp` (mode
  0700), the socket itself 0600, with insecure channel credentials and
  `grpc.default_authority` set to the server's address. grpcio dials `unix:` targets this
  way and speaks HTTP/2 over them. The relay accepts, and for each connection does the TLS
  with Python's `ssl`: ALPN `h2`, the SVID as client certificate, the bundle as the only
  trust, no hostname check, and the trust-domain membership of the server's SPIFFE ID
  that grpcio gave no hook for. It reads the verified chain, anchor included, with
  `_sslobj.get_verified_chain()`, private in the 3.10 image the tests run in (probed there),
  and the public `SSLSocket.get_verified_chain()` where Python has it, then closes both sockets at the deadline and checks
  the clock on each chunk. The channel sees `UNAVAILABLE` ("Socket closed"), and reconnects
  through the relay for the next call, which does a new handshake and is refused once the
  server's certificate has expired. The relay serves one SVID, as each of ADR-0007's
  connections does, and is closed with it; the relay also cuts at the SVID's deadline, so
  cut calls end `UNAVAILABLE` rather than the `CANCELLED` ADR-0007 recorded. The socket is
  reachable only by the user who owns the process: a directory of mode 0700 that is
  removed when the channel closes, a socket of mode 0600, and on Linux a refusal of any
  peer whose `SO_PEERCRED` uid is not the process's. The relay carries bytes, and holds
  the SVID's key only in the `ssl` context.
- **Elixir** (grpc 1.0.5, gun 2.4.1, OTP 28). `Signet.Workload.Rotation` already makes a
  dial per connection. Its TLS options carry a `verify_fun` whose closure sends the
  `notAfter` of each certificate it sees to the dialer. Erlang `ssl` calls it on every
  handshake, with the intermediates (`:valid`) and the leaf (`:valid_peer`), never the
  trust anchor, so the anchor is looked up in the bundle. `:ssl.peercert/1` gives the leaf
  only, and `connection_information/2` no chain, so the `verify_fun` is the route. Gun's
  `await_up` returns after the handshake, so the dialer has the messages by the time
  `Gun.connect` returns, and sets the connection's deadline to the earlier of that and the
  SVID's, less one second; the adapter already closes a connection at its deadline and
  turns a lost connection into `UNAVAILABLE`. The options set `reuse_sessions: false`, so
  no handshake is resumed without the callback. A handshake with an expired server
  certificate fails with `{:tls_alert, {:certificate_expired, _}}`, which the rotation
  logs and refuses the call with `UNAVAILABLE`.

## Consequences

- A stream or restart lock outlives neither end's certificate and is opened again on the
  next connection. A server certificate that SPIRE replaces halfway through its life ends
  a connection at its expiry as the SVID does.
- Every client now fails a call cut at an expiry with `UNAVAILABLE` except Rust, which gives
  `UNKNOWN` for one cut in flight. The Python client changes from `CANCELLED` to
  `UNAVAILABLE` for a cut at its SVID's expiry.
- Python gains a relay: a thread or two for each connection, one hop on loopback, and the
  SVID's private key written for an instant to a file of mode 0600 in the relay's
  directory, because `ssl.SSLContext.load_cert_chain` takes paths only; the file is removed
  as soon as it is loaded. It also now checks the server's SPIFFE ID, which README.md recorded as a gap.
- The C# channel is made for an `http://` address with TLS under it. A caller who reads
  the channel's address sees that scheme.
- Rust gains direct dependencies on `hyper` and an X.509 parser, `x509-parser`, already in
  the lock through `spiffe`.
- A call made before the expiry may still have been carried out when its answer is cut.
- The rule binds the five clients that ADR-0003 and ADR-0004 left open. A caller that
  builds a channel itself from the SVID gets no expiry.

## Alternatives considered

- Check the clock on each call: a stream open at the expiry would carry on.
- A separate probe handshake to read the server's certificate: the connection that carries
  calls may reach another replica with another certificate.
- Python: `grpc.ssl_channel_credentials` with a custom signer (`grpc.experimental`):
  it signs the client's own key, and shows nothing of the server's.
- Python: a connection per SVID closed by the client at the SVID's expiry alone (ADR-0007):
  it cannot see the server's certificate.
- C#: `SslOptions` on the handler with a `ConnectCallback` that returns the plain socket:
  the validation callback cannot be tied to the connection it ran on, so the chain's
  expiry cannot be given to the stream to close.
- Rust: a wrapper type for `Channel`, to map `UNKNOWN` to `UNAVAILABLE`: it changes
  `dial_workload`'s return type, which `gitops_client` and `admin_client` bind.
- Close on a context deadline per call: the same limit as ADR-0004 records.
