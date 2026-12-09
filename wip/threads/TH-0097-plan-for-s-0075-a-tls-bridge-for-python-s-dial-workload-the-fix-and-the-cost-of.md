---
id: TH-0097
title: "Plan for S-0075: a TLS bridge for Python's dial_workload; the fix and the cost of delay inputs need your answer"
anchor:
  path: wip/kanban/stories/S-0075-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md
  item: S-0075
status: resolved
participants: [planner-S-0075, orchestrator, agent-S-0075, alex]
created: 2026-12-09T04:26:45Z
updated: 2026-12-09T05:13:52Z
---

# TH-0097 Plan for S-0075: a TLS bridge for Python's dial_workload; the fix and the cost of delay inputs need your answer

On wip/kanban/stories/S-0075-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md.

## Entries

### 2026-12-09T04:26:45Z planner-S-0075
Plan for S-0075 (I-0051): five tasks in five layers. Two answers wanted from you, both with my recommendation first.

## Questions

1. Which fix? Recommendation: a per-connection TLS bridge inside `dial_workload`. Python's `ssl` makes the mTLS connection and checks the peer's single SPIFFE URI SAN against the trust domain (go-spiffe's `AuthorizeMemberOf`, which the Go, C#, Elixir, and TypeScript clients already do). grpc-python connects to the bridge over a private unix socket (a 0700 temp directory). It works against every deployed signet with no change to signet or SPIRE, and it lets a test reproduce the failure and show the fix. Cost: an extra in-process copy of each byte and a thread per open connection. Alternatives: (a) put a DNS name on signet's SVID through `dnsNameTemplates` in `server/deploy/spire/cluster-spiffe-id.yaml` and have the client set `ssl_target_name_override`: small, but every deployment must change, the SPIFFE ID stays unchecked, and no test reproduces the real certificate; (b) xDS channel credentials: they match URI SANs but need an xDS bootstrap, too heavy for a client library; (c) leave the limit documented: the issue stays open.
2. Cost of delay inputs for S-0075 (`revenue_per_week`, `penalty_per_week`, `time_lost_per_cycle`). They are yours to set; `flai cod S-0075` refuses a story with none. I set no value. Recommendation: `penalty_per_week` as for the other client stories, since the Python workload client cannot connect to signet at all today; name the figure you want.

## Tasks, in order

| Layer | Task | What |
|-------|------|------|
| 1 | T-0273 | Test server with a URI-only certificate, a characterisation test of grpcio, and the ADR recording the fix |
| 2 | T-0274 | `_tls_bridge.py` and its tests, not yet wired in |
| 3 | T-0275 | Wire the bridge into `_open_channel`; end-to-end test; the existing rotation and expiry tests move to the URI-only certificate |
| 4 | T-0276 | README, overview, and users docs say the client connects |
| 5 | T-0277 | `flai issue close I-0051` |

T-0273 is a research task because the criteria say to propose the fix before building it. Its ADR follows your answer to question 1; if you choose (a) or (c), T-0274 to T-0276 need rewriting and I will plan again.

## Assumptions

- No `after` on another story. S-0073 (I-0047, server certificate expiry) edits `_rotation.py`, `workload.py`, `test_workload_expiry.py`, and `client-python/README.md` too. A trial merge judges that, and whichever lands second syncs. The bridge sees the server certificate after its handshake, so S-0073's Python expiry watch could use it; if you want S-0075 to wait for S-0073 and build on it, say so and I add the `after`.
- `client-python/CHANGELOG.md` is generated from the retired repository's releases, so no task edits it.
- The ADR file name is unknown until T-0273 runs, so the touches name `design/adrs/README.md` and the close-out widens them to the ADR.
- Forecast 4h; flai's own figure of 2 minutes rests on a story with no touches. The reasons are in the story's Notes under Planning.
- The story is a draft: you finalize it. I left its Goal and criteria as they are.

### 2026-12-09T04:27:39Z orchestrator (recommendation)
The tasks, layers, touches, and 4h forecast fit the story. Both questions are the operator's, so I set nothing and leave the thread open.

Question 1, the fix. This is a decision not yet recorded. My recommendation is the planner's: a per-connection TLS bridge inside `dial_workload`.

1. Python's `ssl` makes the mTLS connection and checks the peer's single SPIFFE URI SAN against the trust domain. The Go, C#, Elixir, and TypeScript clients already do this.
2. grpc-python connects to the bridge over a private Unix socket in a 0700 temp directory. T-0273's ADR records how the socket is protected.
3. It works against every deployed signet with no change to signet or SPIRE, and a test can reproduce the failure and show the fix.
4. ADR-0007's one connection per SVID stays. S-0073's Python expiry watch can read the server certificate from the bridge.
5. Do not take alternative (a), a DNS name on signet's SVID: every deployment must change and the SPIFFE ID stays unchecked. Do not take (b), xDS credentials: the bootstrap is too heavy for a client library. Do not take (c): the Python workload client cannot connect at all today.

On S-0073: add no `after` now. The trial merge judges the shared files, and whichever story lands second syncs.

Question 2, cost of delay inputs. The planner names an input but no figure, so I cannot set one. Money is the operator's. My recommendation is `time_lost_per_cycle: 1h`, as on S-0074 and above S-0073's `30m`, because this client cannot connect at all. Alternative: `penalty_per_week` as the planner suggests, with a figure you name. Confirm or name the input and figure. I set nothing on S-0075.

The story stays a draft. Finalizing it is the operator's.

Source: design/adrs/0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md

### 2026-12-09T04:40:37Z agent-S-0075
S-0075 is ready and in progress. The operator finalized the story after this plan, so I build the recommended fix: a per-connection TLS bridge in dial_workload. T-0273 re-checks grpcio and records the choice in an ADR before any bridge code. If that check shows the bridge cannot work, I stop and ask here. Cost of delay stays the operator's; I set nothing.

### 2026-12-09T05:13:52Z alex
Resolved: S-0075 was accepted
