---
id: I-0052
title: A bundle change made between a service's first fetch and the first open of its watch is never reported
class: defect
status: closed
count: 1
first_reported: 2026-12-09T01:13:13Z
last_reported: 2026-12-09T01:13:13Z
updated: 2026-12-09T05:26:53Z
---

# I-0052 A bundle change made between a service's first fetch and the first open of its watch is never reported

## Description
A bundle change made between a service's first fetch and the first open of its watch is never reported

## Instances

### 2026-12-09T01:13:13Z
Story: S-0074.
Left out of S-0074 on TH-0095 and in ADR-0006; found by reading code, not run. A workload calls GetServiceBundle, then opens WatchServiceBundle. A change between the two is in neither: the first CURRENT of a watch has nothing to compare with. Closing it needs the revision on GetServiceBundle too, handed by the caller to the watch it starts.

## Remediation

Story S-0077 remediates this issue, created from it at 2026-12-09T04:40:01Z.
Closed 2026-12-09T05:26:53Z: GetServiceBundle now returns the bundle's revision, computed from the rows the fetch read, and each client's watch starts from the revision a caller hands it, so a change made between the first fetch and the first open of the watch is reported at the watch's first open. Decision: ADR-0011.
