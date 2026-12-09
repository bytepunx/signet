---
id: ADR-0010
title: "The Python workload client makes its TLS connection to signet in a bridge that checks the server's SPIFFE ID, because grpc-python accepts a DNS name or IP address SAN only"
status: accepted
date: 2026-12-09
supersedes: []
superseded_by: []
refines: [ADR-0007]
topics: [client-python, python, spiffe, security]
---

# ADR-0010 The Python workload client makes its TLS connection to signet in a bridge that checks the server's SPIFFE ID, because grpc-python accepts a DNS name or IP address SAN only

## Context

signet's workload certificate carries one SAN, a SPIFFE ID as a URI, and no DNS name, IP
address, or subject name ([I-0051](../issues/I-0051-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md)).
grpc-python checks the server certificate's hostname against the target before it lets a
call through, and accepts a DNS name or an IP address SAN only. So `dial_workload` fails
against a real signet with `Hostname Verification Check failed`, and no call is made. The
Go, C#, Elixir, and TypeScript clients check the SPIFFE ID in its place.

`client-python/tests/test_uri_only_server.py` characterises the installed grpcio, 1.83.1,
against a TLS server with exactly that certificate:

- `grpc.secure_channel` fails the first call with `UNAVAILABLE` and the hostname error. The
  TLS handshake itself completes on the server.
- `grpc.ssl_target_name_override` changes the name the check expects, not what it accepts,
  so the same error follows.
- `grpc` and `grpc.experimental` offer no hook that checks the peer's certificate in place
  of the hostname. `grpc.ssl_channel_credentials` takes a root certificate, a key, and a
  chain, and nothing else.

## Decision

`dial_workload` makes the TLS connection to signet itself, with Python's `ssl`, in a bridge
inside the process, and grpc-python talks to the bridge in plaintext over a private unix
socket. Each underlying connection of ADR-0007, one per SVID and trust bundle, has its own
bridge, so ADR-0007's rules for rotation and expiry stand unchanged.

- The bridge presents the SVID's chain and key, and trusts the trust bundle's certificates
  and nothing else. Its hostname check is off, because the check below replaces it.
- After the handshake it takes the peer's leaf certificate and refuses the connection unless
  the leaf has exactly one URI SAN, that is a SPIFFE ID, and that ID is a member of the
  trust domain `dial_workload` was given. This is go-spiffe's `AuthorizeMemberOf`, as the Go
  client does it.
- The socket is in a directory made for it with mode 0700 and the socket has mode 0600, so
  only the process's own user can connect. The directory is removed when the connection
  closes. `ssl` reads a certificate and key from files only, so they are written inside that
  directory and removed as soon as `ssl` has loaded them.
- A target that cannot be reached, a failed handshake, and a refused peer close the grpc side
  of the connection before its HTTP/2 handshake, so a call fails with `UNAVAILABLE` at once
  and not with a hang. grpc reports a closed socket and nothing more, so the bridge keeps the
  reason and logs it, and the channel adds it to the error of a call it can.
- The bridge holds the peer certificate of its connection. The server certificate's expiry
  is not watched here. That is I-0047, and the bridge is where its watch can read the
  certificate.

## Consequences

- `dial_workload` reaches every deployed signet with no change to signet or SPIRE, and the
  server's SPIFFE ID is checked, not only its chain.
- Each byte is copied once more inside the process, and each open connection has a thread
  that copies bytes in either direction, with a clock check at least once a second.
- The client needs unix sockets, as it already does for the Workload API's socket.
- Another process of the same user can connect to the socket and call signet as the
  workload. It could read the SVID's source as well, so nothing is exposed that it did not
  already hold.
- grpc sees an insecure local channel. Its `grpc.ssl_target_name_override`, its
  authority, and its peer identity say nothing about signet.
- The test server of `client-python/tests/uri_only_server.py` stands for signet, so tests of
  this client no longer give their server certificate a DNS name to get past the check.

## Alternatives considered

- A DNS name on signet's SVID through `dnsNameTemplates` in the ClusterSPIFFEID, with
  `ssl_target_name_override`: every deployment must change, the SPIFFE ID stays unchecked,
  and no test shows the real certificate.
- xDS channel credentials: they match URI SANs, but they need an xDS bootstrap, which is too
  much to ask of a client library.
- A loopback TCP port in place of the unix socket: any local user can connect to it.
- Leaving the limit documented: the Python workload client cannot connect at all.
