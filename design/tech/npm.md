---
title: npm (TypeScript publisher)
updated: 2026-12-07
status: active
topics: [release, ci]
---

# npm (TypeScript publisher)

| | |
|---|---|
| Version | 11.21.3, installed by `.github/workflows/release-client-typescript.yml` over the one Node 22 ships |
| Used in | Publishing `@bytepunx/signet-client` |

## Why

The package is published with npm trusted publishing (OIDC), which needs npm 11.5.1 or
later. Node 22 ships npm 10, which signs provenance but uploads unauthenticated, so the
registry answers `E404`.

Considered: running the release on Node 24, which ships npm 11, at whatever version the
runner's Node 24 carries; the pin keeps the publisher's version known. A stored npm token
would give up trusted publishing.
