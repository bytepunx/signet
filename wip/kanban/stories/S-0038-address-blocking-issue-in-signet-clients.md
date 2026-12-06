---
id: S-0038
type: story
nature: remediation
title: Address blocking issue in signet clients
status: ready
owner: alex
created: 2026-12-06T08:53:51Z
updated: 2026-12-06T21:41:44Z
transitions:
  - to: ready
    at: 2026-12-06T08:53:51Z
    by: alex
tags: [client-rust]
topics: [restart-lock]
touches: [client-rust/src/restart.rs, client-rust/Cargo.toml, client-rust/README.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: orchestrator
      seconds: 62
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 25
          output: 216
          cache_read: 699041
          cache_write: 146399
          cost: 0.5796
forecast:
  duration: 20m
  delivery: 2026-12-06T22:29:00Z
  basis: "Raised from flai's 5m (65 s per unit over 5 done remediation stories, size 4) for a test run before and after the fix and a Rust build in Docker with two feature sets; delivery is flai's 22:14 plus the 15m added."
  by: planner-S-0038
  at: 2026-12-06T21:41:44Z
---
# S-0038 Address blocking issue in signet clients

## Goal

signet_client::acquire_lock (0.6.0, and the same on signet's main in client-rust/src/restart.rs) awaits the AcquireRestartLock call, which waits for the response headers, before it sends its first request on the stream. Signet's handler (server/internal/api/locks.go) begins with stream.Recv() and sends nothing before that request arrives. So each side waits for the other, forever. The Node services use a different client and are not affected. Portcullis never restarted under the lock; its earlier restarts were deploy rollouts.

## Acceptance criteria
- [ ] The blocking/deadlock issue no longer exists in any of the client implementations

## Tasks
- T-0144 Queue the first restart-lock request before the Rust client awaits the call
- T-0145 Confirm the other five clients send their first lock request without waiting on signetd

## Notes

### Planning

Planned 2026-12-06.

Finding: only the Rust client deadlocks. Go, Python, TypeScript, C#, and Elixir send their first request without waiting for response headers. T-0145 lists each call and checks it again. This is from reading the code, not from running it against signetd.

Every existing lock test, in all six clients, drives a fake stream that has no response headers to wait for. So none could catch this. T-0144 adds a test with a real gRPC server for Rust.

Where each touch came from (none was declared before planning):

| Touch | From |
|-------|------|
| `client-rust/src/restart.rs` | design: the goal names it |
| `client-rust/Cargo.toml` | co-change: 4 of the 11 commits on the seed paths; the in-process test server may need a dev-dependency feature |
| `client-rust/README.md` | layout: it describes lock acquisition and its tests |

- No folder touch.
- `flai touches suggest` also lists `client-rust/CHANGELOG.md` (no longer maintained, ADR-0001), `src/client.rs`, `src/lib.rs`, `buf.gen.yaml`, an example Dockerfile, and other clients' READMEs. The fix reaches none of them.
- `server/internal/api/locks.go` is not touched: the goal names it as the other side of the wait, and the criterion is about the clients.

Tag `client-rust`: the one component delivered. Topic `restart-lock`, as S-0036 uses it.

No story in `after`: this story reads no other story's output. S-0036 changes the lock code of the server and four other clients, but not the Rust client.

Forecast: 20m, delivery 2026-12-06T22:29:00Z. flai gave 5m and 22:14, from 65 s per unit of size over 5 done remediation stories at size 4. Raised because the test is run before and after the fix, and the Rust tier builds in Docker with and without `spiffe-workload`.

Cost of delay: not set. `flai cod` stops because the story has no inputs and no epic. The inputs are the operator's, and are asked for on the plan's thread.
