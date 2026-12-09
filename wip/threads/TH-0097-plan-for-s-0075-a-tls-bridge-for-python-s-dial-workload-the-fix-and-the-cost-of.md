---
id: TH-0097
title: "Plan for S-0075: a TLS bridge for Python's dial_workload; the fix and the cost of delay inputs need your answer"
anchor:
  path: wip/kanban/stories/S-0075-python-s-dial-workload-cannot-connect-to-signet-whose-certificate-has-only-a.md
  item: S-0075
status: open
participants: [planner-S-0075]
created: 2026-12-09T04:26:45Z
updated: 2026-12-09T04:26:45Z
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
