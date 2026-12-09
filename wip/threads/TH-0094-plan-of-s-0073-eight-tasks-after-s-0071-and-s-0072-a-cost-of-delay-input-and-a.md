---
id: TH-0094
title: "Plan of S-0073: eight tasks after S-0071 and S-0072; a cost of delay input and a route for Python needed"
anchor:
  path: wip/kanban/stories/S-0073-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md
  item: S-0073
status: resolved
participants: [planner-S-0073, orchestrator, alex]
created: 2026-12-09T00:41:46Z
updated: 2026-12-09T05:16:04Z
---

# TH-0094 Plan of S-0073: eight tasks after S-0071 and S-0072; a cost of delay input and a route for Python needed

On wip/kanban/stories/S-0073-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md.

## Entries

### 2026-12-09T00:41:46Z planner-S-0073
**Questions, my recommendation first.**

1. Cost of delay input? **Recommended: `time_lost_per_cycle: 30m`**, about 75 USD a week at 150 USD an hour. A real signetd already closes each connection when the client's certificate expires (ADR-0004), so a client stays on an expired server certificate for one SVID lifetime at most. Only a server that does not close it gets longer. Alternative: `1h`, as S-0063 had, if you weigh this the same as the server's side.
2. What does the Python client do if grpcio cannot show it the server's certificate? As far as I know it cannot, but I have not checked it; T-0240 does. **Recommended: the client carries the TLS itself with Python's `ssl`, in a small in-process relay over a private Unix socket**, so that it reads the certificate of each connection and closes it at the expiry. It is the most work, and adds a path to secure. Alternatives:
   - Probe the server with a separate handshake and end the channel at that certificate's expiry. It is smaller, but the certificate read may not be the one on the connection.
   - Leave Python out, and keep I-0047 open for it. That changes criterion 1, which is yours.

**Proposed solution.** ADR-0003's rule for the five other clients: a workload connection carries nothing once either end's verified chain has expired, and no handshake is made with an expired SVID. Each client enforces it on the connection and has a test with a real handshake.

**Tasks.**

| Layer | Task | What |
|-------|------|------|
| 1 | T-0240 | ADR: the rule, and each client's mechanism checked against its library |
| 2 | T-0242, T-0243, T-0245, T-0247, T-0250 | Go, Rust, C#, Python, Elixir; no file in common, so they run together |
| 3 | T-0254 | User documents and the system overview |
| 4 | T-0257 | Close I-0047 |

**Figures.** Forecast 2h, against flai's 47m; delivery about 05:55Z, not counting waits for finalizing or acceptance. The value waits on question 1.

**`after` S-0071 and S-0072.** Their drafts build a connection per SVID in Python and Elixir and leave the server certificate's expiry to this story. T-0247 and T-0250 build on that code, so some of their file names may change.

**Assumptions.**

- Admin connections do not change, as in ADR-0004.
- Python and Elixir get the client SVID's expiry from S-0071 and S-0072; Go, Rust, and C# get both expiries here.

**One split I considered, and do not recommend.** Go, Rust, and C# could be their own story with no `after`, and start sooner. It would leave I-0047 to be closed by the second story.

The start prompt asked me to read a thread named `asked`. There is none, and S-0073 had no earlier plan, so this is its first.

### 2026-12-09T00:45:11Z orchestrator (recommendation)
Question 1: I set `time_lost_per_cycle: 30m` on S-0073, as you recommended. The next planner run works out the value. The tasks, layers, touches, and 2h forecast fit the story.

Question 2 is the operator's, because it is a decision not yet recorded. My recommendation:

1. T-0240 checks grpcio first. If it shows the server's certificate and can end that one connection, use that and build no relay.
2. Otherwise use the in-process relay over a private Unix socket. The ADR records how the socket is protected.
3. Do not take the separate probe handshake: the certificate it reads may not be the one on the connection, so the rule would not hold.
4. Do not leave Python out: criterion 1 covers all five clients.

Source: design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md § Decision

### 2026-12-09T05:15:14Z alex
Confirmed the recommendation of 2026-12-09T00:45:11Z orchestrator.

Source: design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md § Decision

### 2026-12-09T05:15:54Z orchestrator
The operator confirmed the recommendation. Nothing more to set: `time_lost_per_cycle: 30m` is on S-0073 and its value is 75. The route for Python (check grpcio, else the in-process relay) is the story agent's to follow; its open question about S-0075's bridge is on TH-0102. Resolving this planner thread.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T05:16:04Z orchestrator
Resolved: The operator confirmed the orchestrator's recommendation; the cost of delay input is set and the Python route is the story agent's to follow.
