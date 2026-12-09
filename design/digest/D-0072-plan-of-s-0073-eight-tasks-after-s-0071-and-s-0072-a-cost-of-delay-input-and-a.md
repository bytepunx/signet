---
id: D-0072
title: "Plan of S-0073: eight tasks after S-0071 and S-0072; a cost of delay input and a route for Python needed: Question 1: I set `time_lost_per_cycle: 30m` on S-0073, as you recommended"
kind: answer
sources: [TH-0094]
topics: [spiffe, security, client-go, client-python, client-rust, client-csharp, client-elixir, csharp, elixir, go, python, rust, code, all]
paths: [design/adrs/README.md, client-go/client.go, client-go/expiry.go, client-go/expiry_test.go, client-go/README.md, client-rust/src/client.rs, client-rust/src/expiry.rs, client-rust/src/lib.rs, client-rust/Cargo.toml, client-rust/README.md, client-csharp/WorkloadConnection.cs, client-csharp/ConnectionExpiry.cs, client-csharp/SignetClient.Tests/ConnectionExpiryTests.cs, client-csharp/SignetClient.Tests/SignetClient.Tests.csproj, client-csharp/README.md, client-python/src/signet_client/workload.py, client-python/src/signet_client/_rotation.py, client-python/src/signet_client/expiry.py, client-python/tests/test_rotation.py, client-python/tests/test_workload_expiry.py, client-python/pyproject.toml, client-python/README.md, client-elixir/lib/signet/workload.ex, client-elixir/lib/signet/workload/connection.ex, client-elixir/test/signet/workload/connection_test.exs, client-elixir/test/support/fake_signet_server.ex, client-elixir/test/support/test_certs.ex, client-elixir/README.md, design/tech/grpc-elixir.md, docs/users/index.md, docs/users/elixir-client.md, design/system/overview.md, design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md, design/issues/summary.md, design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md, client-elixir/lib/signet/spiffe/x509_context.ex, client-elixir/lib/signet/workload/rotation.ex]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0072 Plan of S-0073: eight tasks after S-0071 and S-0072; a cost of delay input and a route for Python needed: Question 1: I set `time_lost_per_cycle: 30m` on S-0073, as you recommended

The operator, alex, answered TH-0094 at 2026-12-09T05:15:14Z.

What was asked:

```text
**Questions, my recommendation first.**
```

The answer:

```text
Question 1: I set `time_lost_per_cycle: 30m` on S-0073, as you recommended. The next planner run works out the value. The tasks, layers, touches, and 2h forecast fit the story.

Question 2 is the operator's, because it is a decision not yet recorded. My recommendation:

1. T-0240 checks grpcio first. If it shows the server's certificate and can end that one connection, use that and build no relay.
2. Otherwise use the in-process relay over a private Unix socket. The ADR records how the socket is protected.
3. Do not take the separate probe handshake: the certificate it reads may not be the one on the connection, so the rule would not hold.
4. Do not leave Python out: criterion 1 covers all five clients.

Source: design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md § Decision
```

Source: TH-0094.
