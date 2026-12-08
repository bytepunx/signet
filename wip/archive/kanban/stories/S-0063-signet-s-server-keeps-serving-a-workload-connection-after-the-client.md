---
id: S-0063
type: story
nature: remediation
title: signet's server keeps serving a workload connection after the client certificate on it has expired
status: done
owner: alex
created: 2026-12-07T23:52:35Z
updated: 2026-12-08T05:39:27Z
transitions:
  - to: ready
    at: 2026-12-08T02:48:06Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-08T03:12:54Z
    by: agent-S-0063
  - to: review
    at: 2026-12-08T03:35:54Z
    by: agent-S-0063
  - to: done
    at: 2026-12-08T05:39:27Z
    by: alex
tags: [server]
topics: [server, spiffe, security]
touches: [server/internal/server/server.go, server/internal/server/expiry.go, server/internal/server/expiry_test.go, design/adrs/README.md, design/issues/summary.md, design/issues/I-0038-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md, docs/users/index.md, server/docs/restart-lock.md, server/docs/configuration.md, design/adrs/0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md, design/issues/I-0045-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md, design/issues/I-0046-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md, design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md, design/issues/I-0048-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md, docs/users/elixir-client.md, design/system/overview.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1385
  priced_by: harness
  turns:
    - day: 2026-12-08
      ceremony: 1
      hand_edits: 2
      work: 38
  models:
    - model: claude-sonnet-5-5
      input: 154
      output: 77641
      cache_read: 12471361
      cache_write: 391476
      cost: 3.305
  strategic:
    - kind: planner
      seconds: 126
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 222
          output: 25311
          cache_read: 14600212
          cache_write: 161358
          cost: 3.434
    - kind: orchestrator
      seconds: 75
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 19
          output: 248
          cache_read: 725215
          cache_write: 108505
          cost: 0.5379
cost_of_delay:
  inputs:
    time_lost_per_cycle: 1h
    by: orchestrator
    at: 2026-12-07T23:59:21Z
  value: 150
  by: planner-S-0063
  at: 2026-12-07T23:59:32Z
forecast:
  duration: 35m
  delivery: 2026-12-08T04:09:00Z
  basis: "Its own forecast of 35m; 3rd in the pull order with an in-progress limit of 4, behind S-0061 and S-0062."
  by: flai
  at: 2026-12-08T03:12:49Z
finalized:
  by: alex
  at: 2026-12-08T02:45:54Z
---
# S-0063 signet's server keeps serving a workload connection after the client certificate on it has expired

## Goal

This story remediates [I-0038](../../../design/issues/I-0038-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md), "signet's server keeps serving a workload connection after the client certificate on it has expired". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0038 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0038 is closed with `flai issue close I-0038 --reason` saying what fixed it

## Tasks
- T-0218 End a workload connection when its client certificate expires, with a test that holds one across the expiry
- T-0219 Check the Go, Python, Rust, C#, and Elixir clients for use of expired SVIDs, and record what each does
- T-0220 Document that a workload connection ends when the client certificate expires, and what a client must do
- T-0221 Close I-0038 with what fixed it

## Notes

### Planning

Proposed solution, from I-0038's one instance: the workload listener closes each connection at the `NotAfter` of the client certificate it was authenticated with. That refuses later calls and ends streams, as the instance recommends, and matches what ADR-0003 does in the TypeScript client. The operator ruled that expired SVIDs are not supported (TH-0061, D-0059).

Touches, none declared before. `flai touches suggest`, seeded with `server.go`, `auth.go`, and `server_test.go`, listed files from only 2 commits, such as the CLI and generated stubs; none was taken.

| Touch | From |
|-------|------|
| `server/internal/server/server.go` | design: I-0038 names it |
| `server/internal/server/server_test.go`, `expiry.go`, `expiry_test.go` | layout; the last two are new |
| `server/internal/auth/auth.go`, `auth_test.go` | layout: go-spiffe's `AuthInfo` hides the certificate |
| `design/adrs/README.md` | design: an ADR, since ADR-0003 says the server does not do this |
| the I-0038 file, `design/issues/summary.md` | criteria |
| `docs/users/index.md`, `server/docs/restart-lock.md`, `server/docs/configuration.md` | layout: documents of locks and watch streams |

No folder touch. The new ADR's file and the client issues' files are not known yet; flai adds them as the story writes them. `server/CHANGELOG.md` is left out (ADR-0001). No client code: the check of the five clients records issues only.

No `after`: the story reads no other story's output.

Forecast: `flai forecast` gave 17m. Raised to 35m: the test does a real handshake and waits across an expiry, the certificate's `NotAfter` needs a new route out of the handshake, and the story writes an ADR and reads five clients. Delivery is flai's slot start of about 00:58Z plus 35m times its cycle factor of 1.6.

Cost of delay: 150 USD a week stands as `flai cod` gave it, from `time_lost_per_cycle: 1h` at 150 USD an hour. The orchestrator set that input, the figure recommended on TH-0081.

### Client check (T-0219)

From reading each client's code; no client was run against the new server.

| Client | After signet closes the connection | Gaps |
|--------|------------------------------------|------|
| Go | Connects again with the current SVID, reopens its watch, reports a held lock lost | I-0047, I-0048 |
| Rust, C# | As Go | I-0047, I-0048 |
| Python | Presents the SVID read at dial: stops working until dialed again | I-0045, I-0047, I-0048 |
| Elixir | Presents the SVID read at connect: stops working until connected again | I-0046, I-0047, I-0048 |

Go, Rust, and C# need no change to survive the close. Each builds its TLS from a live X.509 source. go-spiffe's source was read and asks the source on each handshake; the Rust and C# libraries' sources were not read. A replica still queued for the restart lock when the connection closes gets an error, and no client queues again by itself.

### Verification

Criterion 1 rests on `TestWorkloadConnectionEndsAtClientCertificateExpiry`, which does a real mutual-TLS handshake and holds a unary channel, a bundle watch, and a restart lock across the expiry. It failed before the fix.

The branch was also deployed to `s-0063` at f182cfa: signetd started with the new credentials from the cluster's SPIRE and unsealed. No workload connected there, and no expiry was observed there.
