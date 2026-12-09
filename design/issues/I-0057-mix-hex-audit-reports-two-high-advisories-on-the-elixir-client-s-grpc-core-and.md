---
id: I-0057
title: mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record
class: defect
status: closed
count: 1
first_reported: 2026-12-09T01:50:29Z
last_reported: 2026-12-09T01:50:29Z
updated: 2026-12-09T05:29:37Z
---

# I-0057 mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record

## Description
mix hex.audit reports two HIGH advisories on the Elixir client's grpc_core and cowlib that design/tech does not record

## Instances

### 2026-12-09T01:50:29Z
Story: S-0072.
Seen while working S-0072 (scripts/test-client-elixir.sh mix hex.audit): grpc_core 1.0.5 has EEF-CVE-2026-121808 (HIGH, memory exhaustion in the Erlpack codec) and cowlib 2.21.0 has EEF-CVE-2026-113431 (HIGH, HPACK amplification in cow_http2_machine). design/tech/grpc-elixir.md records only EEF-CVE-2026-43966. Neither package was changed by S-0072. Whether either path is reachable from this client was not examined: the client uses the Protobuf codec, and cowlib's HTTP/2 machine runs on what the server sends. Check for fixed releases, upgrade or record why the path is not reachable.

## Remediation

Story S-0076 remediates this issue, created from it at 2026-12-09T04:27:00Z.
Closed 2026-12-09T05:29:37Z: Fixed by S-0076: grpc 1.1.0 (grpc_core 1.1.0), gun 2.7.0 and cowlib 2.23.0 are locked, with cowlib floored at 2.22.0 in client-elixir/mix.exs. mix hex.audit reports no advisory. design/tech/grpc-elixir.md records the three advisories and what fixed them.
