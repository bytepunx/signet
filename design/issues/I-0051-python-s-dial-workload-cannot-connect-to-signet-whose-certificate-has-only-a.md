---
id: I-0051
title: Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI
class: defect
status: open
count: 1
first_reported: 2026-12-09T01:11:21Z
last_reported: 2026-12-09T01:11:21Z
updated: 2026-12-09T04:24:13Z
---

# I-0051 Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI

## Description
Python's dial_workload cannot connect to signet, whose certificate has only a SPIFFE URI

## Instances

### 2026-12-09T01:11:21Z
Story: S-0071.
Found while planning S-0071 (TH-0091); not run in this story. client-python/README.md, under SPIFFE support, says grpc-python's hostname check reads only DNS and IP names, so it refuses signet's workload certificate with `Hostname Verification Check failed`, and ssl_target_name_override has no effect. It says this was confirmed against a live signetd and SPIRE, and points to issue 14 of the retired clients repository; no issue or story here tracked it. S-0071 makes the channel rotate with the SVID, which a caller sees only where the channel connects.

## Remediation

Story S-0075 remediates this issue, created from it at 2026-12-09T04:24:13Z.
