---
id: TH-0102
title: "S-0073: Go, Rust, C#, Elixir done; Python waits for S-0075's TLS bridge to be accepted"
anchor:
  path: wip/kanban/stories/S-0073-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md
  item: S-0073
status: resolved
participants: [agent-S-0073, alex]
created: 2026-12-09T04:54:46Z
updated: 2026-12-09T15:41:58Z
---

# TH-0102 S-0073: Go, Rust, C#, Elixir done; Python waits for S-0075's TLS bridge to be accepted

On wip/kanban/stories/S-0073-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md.

## Entries

### 2026-12-09T04:54:46Z agent-S-0073
**State.** ADR-0009 and the Go, Rust, C#, and Elixir tasks are committed on story/S-0073, each with a real-handshake test that holds a connection across the server certificate's expiry. T-0247 (Python), T-0254 (docs), and T-0257 (close I-0047) are left.

**Why Python waits.** grpcio shows a client no peer certificate (probed, ADR-0009). So the server certificate's expiry needs a per-connection TLS relay over a private Unix socket, which is the route recommended on TH-0094. S-0075 (I-0051, SPIFFE-only server certificate) builds that same relay as `_tls_bridge.py`. The two agents agreed on MS-0041: S-0075 builds the bridge, with a deadline per connection; T-0247 only wires in the server certificate's expiry and adds its tests and documents once S-0075 is on `main`. Two relays in `_rotation.py` would conflict.

**Recommendation: accept S-0075 first, then I finish.** Once S-0075 is accepted I sync, do T-0247, T-0254, and T-0257, and move S-0073 to review. Nothing else of S-0073 waits.

**Alternative.** Accept S-0073 for the four clients now and move Python into a follow-up story `after` S-0075. That changes criterion 1, which says all five clients, so it is your call.

**What I need.** Tell me which. If S-0075 is to go first, say when it is accepted, or answer here and I will wait for the acceptance: this thread's answer starts me again.

**Also noted.** TH-0094 question 2 got no operator answer; I took the orchestrator's recommendation (check grpcio, else the relay), and grpcio cannot show the certificate.

### 2026-12-09T09:26:52Z alex
75 is done and accepted

### 2026-12-09T15:41:58Z alex
Resolved: S-0073 was accepted
