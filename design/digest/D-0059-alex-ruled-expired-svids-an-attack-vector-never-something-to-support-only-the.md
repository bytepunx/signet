---
id: D-0059
title: "alex ruled expired SVIDs an attack vector, never something to support: only the TypeScript client enforces this on open connections so far"
kind: decision
sources: [TH-0061, S-0044, I-0038, S-0063, TH-0081]
topics: [spiffe, security, server, client-go, client-python, client-rust, client-csharp, client-elixir, client-typescript]
paths: [server/internal/server/server.go, server/internal/server/expiry.go, design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md, design/adrs/0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md]
date: 2026-12-07
status: absorbed
absorbed_by: design/adrs/0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md
asked_again: []
cited: [S-0063, S-0073, TH-0081, TH-0091]
---

# D-0059 alex ruled expired SVIDs an attack vector, never something to support: only the TypeScript client enforces this on open connections so far

The operator, alex, sent S-0044 back from review (TH-0061):

> The typescript client needs to be updated to implement SVID rotation rather than relying on expired SVIDs to continue working. We should also not support expired SVIDs as this is an attack vector rather than a "feature"

ADR-0003 applies this to the TypeScript client. Since S-0063, accepted 2026-12-08, signetd applies it too: ADR-0004 closes a workload connection when the client certificate on it expires, with no grace period. So the title's "only the TypeScript client" is no longer true.

The plan thread of S-0063 (TH-0081) said that Python and Elixir channels would stop working at expiry until they dial again. The close was not weakened or delayed for that. I-0045 to I-0048, open when this was written, record what the clients still do.

Sources: TH-0061, S-0044 (`wip/archive/agents/S-0044.md`, Decisions), I-0038, S-0063 (`wip/archive/agents/S-0063.md`, Decisions), TH-0081.
