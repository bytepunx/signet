---
id: I-0036
title: flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later
class: defect
status: open
count: 1
first_reported: 2026-12-07T20:02:04Z
last_reported: 2026-12-07T20:02:04Z
updated: 2026-12-07T20:18:41Z
---

# I-0036 flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later

## Description
flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later

## Instances

### 2026-12-07T20:02:04Z
Story: S-0045.
Reproduced in a scratch clone: `flai issue new` with a bare URL in `--note` wrote a file that `scripts/lint-md.sh` fails on (MD034). flai lints what it writes under `wip/` only. Both lines of I-0033 got in this way. `scripts/test.sh` now stops one committed on a story branch before the close-out. One written in the main checkout, or by `flai verify --record-issues` after the test tiers ran, can still reach `main` and fail the check there and the next story's close-out. The fix belongs to flai, in the system-flow repository.

## Remediation

Story S-0046 remediates this issue, created from it at 2026-12-07T20:18:41Z.
