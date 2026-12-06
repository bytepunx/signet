---
id: S-0038
type: story
nature: remediation
title: Address blocking issue in signet clients
status: done
owner: alex
created: 2026-12-06T08:53:51Z
updated: 2026-12-06T23:05:42Z
transitions:
  - to: ready
    at: 2026-12-06T08:53:51Z
    by: alex
  - to: in-progress
    at: 2026-12-06T22:15:20Z
    by: agent-S-0038
  - to: review
    at: 2026-12-06T22:52:29Z
    by: agent-S-0038
  - to: done
    at: 2026-12-06T23:05:42Z
    by: alex
tags: [client-rust]
topics: [restart-lock]
touches: [client-rust/src/restart.rs, client-rust/README.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/summary.md, design/issues/I-0023-the-rust-test-tier-can-test-another-worktree-s-build-because-every-worktree.md, design/issues/I-0024-cancelling-the-rust-client-s-watch-bundle-has-no-effect-until-the-first-change.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 2234
  priced_by: harness
  turns:
    - day: 2026-12-06
      ceremony: 1
      hand_edits: 1
      work: 118
  models:
    - model: claude-sonnet-5-5
      input: 320
      output: 67307
      cache_read: 24426564
      cache_write: 354318
      cost: 4.2734
  strategic:
    - kind: planner
      seconds: 2073
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 205
          output: 31766
          cache_read: 14238743
          cache_write: 167099
          cost: 2.4103
    - kind: orchestrator
      seconds: 82
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 39
          output: 349
          cache_read: 985128
          cache_write: 232898
          cost: 0.8238
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1h
    by: alex
    at: 2026-12-06T22:14:58Z
  value: 150
  by: planner-S-0038
  at: 2026-12-06T22:15:12Z
forecast:
  duration: 20m
  delivery: 2026-12-07T02:09:00Z
  basis: "Its own forecast of 20m; 3rd in the pull order with an in-progress limit of 4, behind S-0022, S-0023, S-0036, S-0039, S-0024 and S-0025."
  by: flai
  at: 2026-12-06T22:14:53Z
---
# S-0038 Address blocking issue in signet clients

## Goal

signet_client::acquire_lock (0.6.0, and the same on signet's main in client-rust/src/restart.rs) awaits the AcquireRestartLock call, which waits for the response headers, before it sends its first request on the stream. Signet's handler (server/internal/api/locks.go) begins with stream.Recv() and sends nothing before that request arrives. So each side waits for the other, forever. The Node services use a different client and are not affected. Portcullis never restarted under the lock; its earlier restarts were deploy rollouts.

## Acceptance criteria
- [x] The blocking/deadlock issue no longer exists in any of the client implementations

## Tasks
- T-0144 Queue the first restart-lock request before the Rust client awaits the call
- T-0145 Confirm the other five clients send their first lock request without waiting on signetd

## Notes

### Verification

Criterion 1 was verified by running each client against a stand-in server that, like signetd, sends nothing before the first request:

- Rust: `main`'s client hangs against a Go gRPC server, and the fixed client acquires and releases. Three new tests in `client-rust/src/restart.rs` cover the same.
- Go, Python, TypeScript, C#, and Elixir: each acquires and releases. None needed a change.

Not verified: the real `signetd` binary and SPIFFE mTLS. The kluster namespace was not deployed, because S-0024 and S-0025 held both namespaces `kluster.agent_namespaces` allows.

The fix reaches a Rust service only when `signet-client` is published and the service upgrades. E-0004 records that the Rust release of 2026-11-06 failed, so check that the new version reaches crates.io.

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
- `server/internal/api/locks.go` is not touched. TH-0048 settled it: signetd stays unchanged and the fix stays in the clients.

Tag `client-rust`: the one component delivered. Topic `restart-lock`, as S-0036 uses it.

No story in `after`: this story reads no other story's output. S-0036 changes the lock code of the server and four other clients, but not the Rust client.

Forecast: 20m. flai gave 5m, from 65 s per unit of size over 5 done remediation stories at size 4. Raised because the test is run before and after the fix, and the Rust tier builds in Docker with and without `spiffe-workload`. flai moves the delivery as the pull order changes, so the front matter holds the current one.

Cost of delay: 150.00 USD a week, as `flai cod` gives it: 1h of time lost per 168h cycle at 150 USD an hour. Not adjusted. The 1h input was set on 2026-12-06 after TH-0048.
