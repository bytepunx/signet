---
id: I-0036
title: flai writes unlinted text into design/issues, so a note with a bare URL fails the markdown lint later
class: defect
status: closed
count: 1
first_reported: 2026-12-07T20:02:04Z
last_reported: 2026-12-07T20:02:04Z
updated: 2026-12-07T23:12:13Z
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
Closed 2026-12-07T23:12:13Z: Fixed by S-0046: `scripts/lint-md.sh` leaves out the files flai writes in `design/issues`, `I-*.md` and `summary.md`, so the text of an issue cannot fail the markdown lint. `scripts/test-lint-md.sh` reproduces the cause with MD034 and MD037. flai still writes those files unlinted: changing that is work in the system-flow repository, which S-0046 does not make.
