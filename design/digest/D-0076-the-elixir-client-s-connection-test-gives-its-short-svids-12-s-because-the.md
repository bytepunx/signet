---
id: D-0076
title: The Elixir client's connection test gives its short SVIDs 12 s, because the client closes a second before expiry and a 6 s SVID left only 5 s to connect in
kind: cause
sources: [I-0058, S-0080, S-0077]
topics: [client-elixir, elixir]
paths: [client-elixir/test/signet/workload/connection_test.exs]
date: 2026-12-09
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0076 The Elixir client's connection test gives its short SVIDs 12 s, because the client closes a second before expiry and a 6 s SVID left only 5 s to connect in

The connection test in `client-elixir/test/signet/workload/connection_test.exs` failed in S-0077's close-out with `no unexpired X.509-SVID from the SPIFFE workload API` ([I-0058](../issues/I-0058-the-elixir-client-s-connection-test-fails-when-a-6-s-svid-expires-before-the.md)). It issued an SVID valid for 6 s, and the client closes its connection a second ahead of expiry, so only 5 s were usable: a host stalled past 5 s found nothing unexpired. The tier passed again at the same head, so it was a flake, not S-0077's change.

S-0080's fix (T-0297) gives the short SVIDs 12 s and widens the waits after a close to 25 s; `client-elixir/lib` is unchanged. No test reproduces the cause, since it needs a host stalled past 5 s. The check was the file passing alone and in 3 of 3 runs under a load average above 60, made with 48 busy loops on the 24-CPU host: `scripts/elixir-lock.sh` serializes Elixir runs in one worktree, so several `mix test` runs could not start at once. A test that issues a short-lived SVID leaves room for the client's early close and a stalled host.

Sources: I-0058, S-0080 (`wip/archive/agents/S-0080.md`, Decisions), S-0077.
