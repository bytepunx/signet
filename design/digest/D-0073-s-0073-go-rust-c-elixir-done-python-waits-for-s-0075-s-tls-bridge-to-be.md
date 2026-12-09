---
id: D-0073
title: "S-0073: Go, Rust, C#, Elixir done; Python waits for S-0075's TLS bridge to be accepted: 75 is done and accepted"
kind: answer
sources: [TH-0102]
topics: [spiffe, security, client-go, client-python, client-rust, client-csharp, client-elixir, csharp, elixir, go, python, rust, code, all]
paths: [design/adrs/README.md, client-go/client.go, client-go/expiry.go, client-go/expiry_test.go, client-go/README.md, client-rust/src/client.rs, client-rust/src/expiry.rs, client-rust/src/lib.rs, client-rust/Cargo.toml, client-rust/README.md, client-csharp/WorkloadConnection.cs, client-csharp/ConnectionExpiry.cs, client-csharp/SignetClient.Tests/ConnectionExpiryTests.cs, client-csharp/SignetClient.Tests/SignetClient.Tests.csproj, client-csharp/README.md, client-python/src/signet_client/workload.py, client-python/src/signet_client/_rotation.py, client-python/src/signet_client/expiry.py, client-python/tests/test_rotation.py, client-python/tests/test_workload_expiry.py, client-python/pyproject.toml, client-python/README.md, client-elixir/lib/signet/workload.ex, client-elixir/lib/signet/workload/connection.ex, client-elixir/test/signet/workload/connection_test.exs, client-elixir/test/support/fake_signet_server.ex, client-elixir/test/support/test_certs.ex, client-elixir/README.md, design/tech/grpc-elixir.md, docs/users/index.md, docs/users/elixir-client.md, design/system/overview.md, design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md, design/issues/summary.md, design/adrs/0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md, client-elixir/lib/signet/spiffe/x509_context.ex, client-elixir/lib/signet/workload/rotation.ex]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0073 S-0073: Go, Rust, C#, Elixir done; Python waits for S-0075's TLS bridge to be accepted: 75 is done and accepted

The operator, alex, answered TH-0102 at 2026-12-09T09:26:52Z.

What was asked:

```text
**State.** ADR-0009 and the Go, Rust, C#, and Elixir tasks are committed on story/S-0073, each with a real-handshake test that holds a connection across the server certificate's expiry. T-0247 (Python), T-0254 (docs), and T-0257 (close I-0047) are left.
```

The answer:

```text
75 is done and accepted
```

Source: TH-0102.
