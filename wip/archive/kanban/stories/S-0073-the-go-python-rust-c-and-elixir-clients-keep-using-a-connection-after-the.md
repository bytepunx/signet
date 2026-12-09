---
id: S-0073
type: story
nature: remediation
title: "The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired"
status: done
owner: alex
created: 2026-12-09T00:36:54Z
updated: 2026-12-09T15:41:58Z
transitions:
  - to: ready
    at: 2026-12-09T01:13:12Z
    by: alex
  - to: in-progress
    at: 2026-12-09T04:27:04Z
    by: agent-S-0073
  - to: review
    at: 2026-12-09T09:41:27Z
    by: agent-S-0073
  - to: done
    at: 2026-12-09T15:41:58Z
    by: alex
blocked:
  - from: 2026-12-09T04:54:58Z
    until: 2026-12-09T04:55:07Z
    reason: awaiting the operator on TH-0102
  - from: 2026-12-09T04:55:14Z
    until: 2026-12-09T05:29:47Z
    reason: awaiting the operator on TH-0102
  - from: 2026-12-09T05:29:56Z
    until: 2026-12-09T09:26:52Z
    reason: awaiting the operator on TH-0102
tags: [client-go, client-python, client-rust, client-csharp, client-elixir]
topics: [spiffe, security, client-go, client-python, client-rust, client-csharp, client-elixir]
touches: [design/adrs/README.md, client-go/client.go, client-go/expiry.go, client-go/expiry_test.go, client-go/README.md, client-rust/src/client.rs, client-rust/src/expiry.rs, client-rust/src/lib.rs, client-rust/Cargo.toml, client-rust/README.md, client-csharp/WorkloadConnection.cs, client-csharp/ConnectionExpiry.cs, client-csharp/SignetClient.Tests/ConnectionExpiryTests.cs, client-csharp/SignetClient.Tests/SignetClient.Tests.csproj, client-csharp/README.md, client-python/src/signet_client/workload.py, client-python/src/signet_client/_rotation.py, client-python/tests/test_workload_expiry.py, client-python/README.md, client-elixir/lib/signet/workload.ex, client-elixir/lib/signet/workload/connection.ex, client-elixir/test/signet/workload/connection_test.exs, client-elixir/test/support/fake_signet_server.ex, client-elixir/test/support/test_certs.ex, client-elixir/README.md, design/tech/grpc-elixir.md, docs/users/index.md, docs/users/elixir-client.md, design/system/overview.md, design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md, design/issues/summary.md, design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md, client-elixir/lib/signet/spiffe/x509_context.ex, client-elixir/lib/signet/workload/rotation.ex, client-python/src/signet_client/_tls_bridge.py, client-python/tests/test_tls_bridge.py, client-python/tests/uri_only_server.py]
after: [S-0071, S-0072]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 2559
  priced_by: harness
  turns:
    - day: 2026-12-09
      ceremony: 2
      work: 54
  models:
    - model: claude-sonnet-5-5
      input: 484
      output: 247976
      cache_read: 24850521
      cache_write: 1081374
      cost: 8.3414
  strategic:
    - kind: planner
      seconds: 1353
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 73
          output: 13761
          cache_read: 5884622
          cache_write: 60370
          cost: 0.9677
    - kind: orchestrator
      seconds: 64
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 41
          output: 376
          cache_read: 1024975
          cache_write: 212887
          cost: 0.8093
cost_of_delay:
  inputs:
    time_lost_per_cycle: 30m
    by: orchestrator
    at: 2026-12-09T00:42:54Z
  value: 75
  by: planner-S-0073
  at: 2026-12-09T00:43:09Z
forecast:
  duration: 2h
  delivery: 2026-12-09T13:11:00Z
  basis: "Its own forecast of 2h; 1st in the pull order with an in-progress limit of 4, with nothing ahead of it."
  by: flai
  at: 2026-12-09T04:27:00Z
finalized:
  by: alex
  at: 2026-12-09T01:13:10Z
---
# S-0073 The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired

## Goal

This story remediates [I-0047](../../../design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md), "The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0047 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0047 is closed with `flai issue close I-0047 --reason` saying what fixed it

## Tasks
- T-0240 Record in an ADR when a client's workload connection ends, and how each of the five clients enforces it
- T-0242 End a Go client's workload connection when either end's certificate expires
- T-0243 End a Rust client's workload connection when either end's certificate expires
- T-0245 End a C# client's workload connection when either end's certificate expires
- T-0247 End a Python client's workload connection when either end's certificate expires
- T-0250 End an Elixir client's workload connection when either end's certificate expires
- T-0254 Document that every client ends a connection when the server's certificate expires
- T-0257 Close I-0047 with what fixed it

## Notes

### Planning

Proposed solution, from I-0047's one instance: apply ADR-0003's rule to the five other clients. A workload connection carries nothing once either end's verified chain has expired, and no handshake is made with an expired SVID. The operator ruled that expired SVIDs are not supported (TH-0061, D-0059). The plan and its questions are on TH-0094.

Touches, none declared before. `flai touches suggest`, seeded with the five files I-0047 names, listed files from only 2 of 14 commits each, such as generated stubs and examples. Only the client READMEs it listed were taken.

| Touch | From |
|-------|------|
| `client-go/client.go`, `client-rust/src/client.rs`, `client-csharp/WorkloadConnection.cs`, `client-python/src/signet_client/workload.py`, `client-elixir/lib/signet/workload.ex` | design: I-0047 names them |
| the five client `README.md` files | co-change for Go, C#, and Rust; layout for Python and Elixir |
| `client-go/expiry.go`, `client-go/expiry_test.go`, `client-rust/src/expiry.rs`, `client-csharp/ConnectionExpiry.cs`, `client-csharp/SignetClient.Tests/ConnectionExpiryTests.cs`, `client-python/src/signet_client/expiry.py` | layout: new files, names predicted |
| `client-rust/src/lib.rs`, `client-rust/Cargo.toml`, `client-csharp/SignetClient.Tests/SignetClient.Tests.csproj`, `client-python/pyproject.toml` | layout: a module or a test dependency |
| `client-python/src/signet_client/_rotation.py`, `client-python/tests/test_rotation.py`, `client-python/tests/test_workload_expiry.py` | design: the tasks of S-0071 write them |
| `client-elixir/lib/signet/workload/connection.ex`, `client-elixir/test/signet/workload/connection_test.exs`, `client-elixir/test/support/fake_signet_server.ex`, `design/tech/grpc-elixir.md` | design: the tasks of S-0072 write them |
| `client-elixir/test/signet/workload_test.exs`, `client-elixir/test/support/test_certs.ex` | layout |
| `design/adrs/README.md` | design: an ADR, since ADR-0003 binds the TypeScript client alone |
| `docs/users/index.md`, `docs/users/elixir-client.md`, `design/system/overview.md` | design: they describe the expiry, and the first names I-0047 as open |
| the I-0047 file, `design/issues/summary.md` | criteria |

No folder touch. The new ADR's file is not known yet; flai adds it as the story writes it. The `CHANGELOG.md` files are left out (ADR-0001).

`after`:

- S-0071: this story reads the Python channel it writes, a connection per SVID in `_rotation.py`, and adds the server certificate's expiry to it. S-0071's plan leaves that expiry to I-0047.
- S-0072: this story reads the Elixir connection per SVID it writes in `workload/connection.ex`, and its test server, and adds the same. Its plan leaves that expiry to this story.

Forecast: `flai forecast` gave 47m from 11 done stories. Raised to 2h. Each of five toolchains needs a new test that holds a connection across a real expiry. grpcio is not known to show a client the server's certificate, so Python may need a TLS relay. S-0044, the same rule in one client, took 82m. Delivery is S-0072's forecast delivery of 02:11Z plus 2h times flai's cycle factor of 1.87. It does not count the wait for this draft to be finalized, or for S-0071 and S-0072 to be accepted.

Cost of delay: 75 USD a week stands as `flai cod` gave it, from `time_lost_per_cycle: 30m` at 150 USD an hour. The orchestrator set that input, the figure recommended on TH-0094.
