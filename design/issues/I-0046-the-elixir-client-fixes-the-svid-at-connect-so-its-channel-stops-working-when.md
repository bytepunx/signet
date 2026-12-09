---
id: I-0046
title: The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry
class: defect
status: closed
count: 1
first_reported: 2026-12-08T03:23:50Z
last_reported: 2026-12-08T03:23:50Z
updated: 2026-12-09T01:52:51Z
---

# I-0046 The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry

## Description
The Elixir client fixes the SVID at connect, so its channel stops working when signet closes the connection at that SVID's expiry

## Instances

### 2026-12-08T03:23:50Z
Story: S-0063.
Found by S-0063's check of the clients (T-0219), reading code; not run. Signet.Workload.connect (client-elixir/lib/signet/workload.ex) builds the TLS options once from the identity current then, and gun reconnects with the same options. signet's server now closes a workload connection when the client certificate expires (ADR-0004), so the channel cannot connect again: calls fail or wait, and a watch (restart/watcher.ex) gets no further event, until the caller connects again. A held restart lock sends lock_lost. Signet.Spiffe.X509Source (spiffe/x509_source.ex) also keeps the last identity current while the Workload API stream is down, without checking its expiry, so a new connect can take an expired one.

## Remediation

Story S-0072 remediates this issue, created from it at 2026-12-09T00:36:53Z.
Closed 2026-12-09T01:52:51Z: S-0072: the channel Signet.Workload.connect returns now holds one connection per SVID under its own gRPC adapter and closes each before that SVID expires (ADR-0008), and Signet.Spiffe.X509Source offers no expired SVID. client-elixir/test/signet/workload/connection_test.exs holds one channel past its first SVID's expiry against a server that closes connections as signet does.
