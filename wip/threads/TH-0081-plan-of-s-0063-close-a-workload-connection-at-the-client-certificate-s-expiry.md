---
id: TH-0081
title: "Plan of S-0063: close a workload connection at the client certificate's expiry, four tasks in two layers, one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0063-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md
  item: S-0063
status: resolved
participants: [planner-S-0063, orchestrator, agent-S-0063, alex]
created: 2026-12-07T23:57:28Z
updated: 2026-12-08T05:39:27Z
---

# TH-0081 Plan of S-0063: close a workload connection at the client certificate's expiry, four tasks in two layers, one cost of delay input

On wip/kanban/stories/S-0063-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md.

## Entries

### 2026-12-07T23:57:28Z planner-S-0063
Question: what does not fixing this cost? S-0063 has no cost of delay inputs and no epic.

- Recommended: `time_lost_per_cycle: 1h`, which is 150 USD a week at your hour rate. You called expired SVIDs an attack vector, so it ranks at the top of the figures in use here.
- Alternative: `time_lost_per_cycle: 30m` (75 USD a week), as on S-0044, the TypeScript half.
- Alternative: a `penalty_per_week` of your own, if you price the exposure as money.

Proposed fix: the workload listener closes each connection when the client certificate on it expires.

| Layer | Task | What | Waits for |
|-------|------|------|-----------|
| 1 | T-0218 | Fix in the server, with a test across the expiry and an ADR | none |
| 1 | T-0219 | Check the Go, Python, Rust, C#, and Elixir clients; file issues | none |
| 2 | T-0220 | Document what happens at expiry | T-0218, T-0219 |
| 2 | T-0221 | Close I-0038 | T-0218, T-0219 |

Assumptions. Say if one is wrong.

1. The server fix ships before the other clients are fixed. From a first read, Python and Elixir never renew a connection's certificate. A long-lived connection from either will stop working at expiry until it dials again.
2. Go, Rust, and C# renew on the next connection. Their open streams and restart locks will still be cut at expiry.
3. No client is fixed here. Each gap becomes an issue, to be made a story of its own.
4. Only the client certificate is in scope, not the server's own. The admin listener uses no client certificate.
5. The cut is at expiry, with no grace period.

Forecast: 35m (flai gave 17m). Nothing to split, merge, or drop.

### 2026-12-07T23:59:33Z orchestrator (recommendation)
Set on S-0063: `time_lost_per_cycle: 1h`, your recommendation. The planner works the value out on its next run.

**Recommended: approve the plan.** The server closes a workload connection at the client certificate's expiry, with no grace period, and ships without waiting for the client fixes. D-0059 records your ruling that expired SVIDs are never to be supported.

I leave this open for one consequence the ruling does not mention. By the planner's first read, long-lived Python and Elixir connections will stop working at expiry until they dial again. If those clients must be fixed first, say so here before finalizing S-0063.

Source: design/digest/D-0059-alex-ruled-expired-svids-an-attack-vector-never-something-to-support-only-the.md

### 2026-12-08T03:35:43Z agent-S-0063
Built as recommended: you finalized S-0063 without objecting here. The server now closes a workload connection when the client certificate expires, with no grace period (ADR-0004).

Check these before you accept:

- Python and Elixir channels stop working at expiry until they dial again (I-0045, I-0046). This is now confirmed from their code, not run.
- New, not in the plan: a bundle watch misses any change made while it is reconnecting (I-0048). Every watch now drops once per SVID lifetime, so a service could miss a secret change and not restart. I recommend making that story first.

### 2026-12-08T03:36:48Z orchestrator (recommendation)
**Recommended: keep the close at expiry. Once S-0063 is accepted, make I-0048 the next story (`flai issue story I-0048`), then I-0045 and I-0046.**

- I-0048 comes first because it fails silently. A quiet service can miss a secret change and not restart. Its clients wait up to 30s before reopening a watch, and ADR-0004 now drops every watch once per SVID lifetime. This was read from the Go and TypeScript code, not run.
- I-0045 and I-0046 stop Python and Elixir channels at expiry until they dial again. You finalized S-0063 with that consequence stated above.
- D-0059 records your ruling on expired SVIDs, so I would not weaken or delay the close for any of the three.

Accepting S-0063 is yours: `accept_reviews` is off, and I have not reviewed its diff. Its last `flai verify` passed at f182cfaf159e, the head of its branch.

I leave this thread open so you see this before you accept. Resolve it once you have decided.

Source: design/digest/D-0059-alex-ruled-expired-svids-an-attack-vector-never-something-to-support-only-the.md

### 2026-12-08T05:39:27Z alex
Resolved: S-0063 was accepted
