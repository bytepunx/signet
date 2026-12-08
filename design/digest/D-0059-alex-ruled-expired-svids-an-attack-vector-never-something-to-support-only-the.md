---
id: D-0059
title: "alex ruled expired SVIDs an attack vector, never something to support: only the TypeScript client enforces this on open connections so far"
kind: decision
sources: [TH-0061, S-0044, I-0038]
topics: [spiffe, security, server, client-go, client-python, client-rust, client-csharp, client-elixir, client-typescript]
paths: [server/internal/server/server.go, design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: [S-0063, TH-0081]
---

# D-0059 alex ruled expired SVIDs an attack vector, never something to support: only the TypeScript client enforces this on open connections so far

The operator, alex, sent S-0044 back from review (TH-0061):

> The typescript client needs to be updated to implement SVID rotation rather than relying on expired SVIDs to continue working. We should also not support expired SVIDs as this is an attack vector rather than a "feature"

ADR-0003 applies this to the TypeScript client: a connection carries nothing once either end's certificate has expired, so a long stream or restart lock fails then and is opened again. The ADR binds that client alone.

signet's server checks the client certificate at the TLS handshake only, so it keeps serving a connection after that certificate expires. I-0038 records this, with checking the Go, Python, Rust, C#, and Elixir clients for the same behaviour. It was open when this was written.

Sources: TH-0061, S-0044 (`wip/archive/agents/S-0044.md`, Decisions), I-0038.
