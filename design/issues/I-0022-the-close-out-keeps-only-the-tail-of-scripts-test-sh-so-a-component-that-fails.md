---
id: I-0022
title: The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause
class: efficiency
status: open
count: 1
cost: 10m
first_reported: 2026-12-06T22:29:06Z
last_reported: 2026-12-06T22:29:06Z
updated: 2026-12-07T23:52:33Z
---

# I-0022 The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause

## Description
The close-out keeps only the tail of scripts/test.sh, so a component that fails before the last one leaves no cause

## Instances

### 2026-12-06T22:29:06Z
Story: S-0039.
S-0039 close-out round 2, 2026-12-06T22:22Z at 831bffc: stopped at the test tier with "test.sh: failed: client-rust". The job log and verify record hold only client-elixir's output, which runs last and passed (97 tests, 0 failures), so why client-rust failed is unknown. Round 1 of the same job had passed every component, and flai test passed again afterwards, so the failure was intermittent. S-0039 changes no Rust file.

## Remediation

Story S-0055 remediates this issue, created from it at 2026-12-07T23:52:33Z.
