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

The floor is 1.14.3 because `spiffe` requires it. Below that, npm installs two copies, and
credentials made by one are refused by the other.

## Experimental certificate provider API

SVID rotation uses `experimental.CertificateProvider` and
`experimental.createCertificateProviderChannelCredentials`. `X509Source`
(`client-typescript/src/x509source.ts`) is the provider.

- Each new TLS handshake takes the provider's latest certificate, key, and trust bundle.
- An open connection keeps the certificate it was made with.
- grpc-js removes its listeners when it drops a subchannel and adds them again later, so a
  listener added late must get the current values at once.
- `checkServerIdentity` is passed through.

grpc-js marks the API experimental, so a minor release may change it.
`client-typescript/src/rotation.test.ts` rotates against real handshakes and would fail then.

The Workload API stream itself is not read with grpc-js
([ADR-0002](../adrs/0002-the-typescript-client-follows-the-spiffe-workload-api-stream-over-node-http2-so.md)).

## Alternatives considered

- `grpc` (the native binding): deprecated.
- Rebuild the channel with new static credentials on each rotation: every caller holds the
  client object, so it cannot be swapped under them.
