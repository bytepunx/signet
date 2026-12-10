---
id: I-0054
title: The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record
class: defect
status: closed
count: 1
first_reported: 2026-12-09T01:27:10Z
last_reported: 2026-12-09T01:27:10Z
updated: 2026-12-10T20:40:24Z
---

# I-0054 The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record

## Description
The Elixir client's pinned cowlib and grpc_core carry two high advisories that design/tech does not record

## Instances

### 2026-12-09T01:27:10Z
Story: S-0074.
`scripts/test-client-elixir.sh mix hex.audit` on 2026-12-09: cowlib 2.21.0 has CVE-2026-113431 (HIGH, HPACK amplification memory exhaustion) and grpc_core 1.0.5 has CVE-2026-121808 (HIGH, memory exhaustion in the Erlpack codec). design/tech/grpc-elixir.md records only CVE-2026-43966. Whether either is reachable from this client was not assessed, nor whether a fixed release exists. The test tier does not run the audit, so nothing fails on a new advisory.

## Remediation

Story S-0078 remediates this issue, created from it at 2026-12-09T04:40:01Z.

Story S-0085 remediates this issue, created from it at 2026-12-10T20:36:43Z.
Closed 2026-12-10T20:40:24Z: Fixed by S-0076, which closed the duplicate I-0057: grpc_core 1.1.0 and cowlib 2.23.0 are locked, and design/tech/grpc-elixir.md records the advisories.
