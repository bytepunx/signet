---
title: "@grpc/grpc-js (TypeScript gRPC client)"
updated: 2026-12-07
status: active
topics: [client-typescript, grpc]
---

# @grpc/grpc-js

| | |
|---|---|
| Version | `^1.14.3`, locked at 1.14.4 |
| Used in | `client-typescript/`: every connection to signet, and the stubs in `src/gen` |
| Pinned in | `client-typescript/package.json` and `package-lock.json` |

## Why

`@grpc/grpc-js` is the maintained pure-JavaScript gRPC implementation for Node, and the one
`ts-proto` generates stubs for.

The floor is 1.14.3 for two reasons:

- `spiffe` requires it, so npm installs a single copy.
- The rotating channel implements grpc-js's channel interface, and is tested on this range.

## Rotation and expiry

`client-typescript/src/rotating-channel.ts` implements `ChannelInterface` and is passed to
each client as `channelOverride`. It holds one grpc-js `Channel` per SVID
([ADR-0003](../adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md)).

- Each `Channel` sets `grpc.use_local_subchannel_pool`, or grpc-js would reuse the connection
  of an earlier SVID.
- `checkServerIdentity` runs at each handshake. It refuses an expired server certificate and
  records when it expires.
- At expiry, calls are cancelled with `cancelWithStatus` and the `Channel` is closed.
- grpc-js reports no status to a call cancelled before it starts. The rotating channel does.

`client-typescript/src/rotation.test.ts` uses real handshakes, so a change in this behaviour
would fail it.

The Workload API stream itself is not read with grpc-js
([ADR-0002](../adrs/0002-the-typescript-client-follows-the-spiffe-workload-api-stream-over-node-http2-so.md)).

## Alternatives considered

- `grpc` (the native binding): deprecated.
- grpc-js's experimental certificate provider: it changes what the next handshake presents,
  but cannot close a connection whose certificate has expired.
