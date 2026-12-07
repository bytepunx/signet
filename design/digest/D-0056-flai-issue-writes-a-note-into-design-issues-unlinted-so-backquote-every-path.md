---
id: D-0056
title: "`flai issue` writes a note into `design/issues` unlinted, so backquote every path and URL in it or the markdown lint in `scripts/test.sh` fails"
kind: cause
sources: [S-0045, I-0033, I-0036]
topics: [flai, issues, testing, ci]
paths: [design/issues, scripts/lint-md.sh, scripts/test.sh]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0056 `flai issue` writes a note into `design/issues` unlinted, so backquote every path and URL in it or the markdown lint in `scripts/test.sh` fails

The system-flow check failed on every push to main on two lint findings in issue files: MD037 in I-0012 and MD034, a bare URL, in I-0020. Both lines were written by `flai issue new --commit` on a story branch, because flai lints what it writes under `wip/` only.

S-0045 made `scripts/test.sh` run `scripts/lint-md.sh`, so such a line committed on a story branch now stops that story's close-out. One written in the main checkout, or by `flai verify --record-issues` after the test tiers ran, can still reach `main`. The fix belongs to flai: I-0036 records it and was open when this was written.

Sources: S-0045 (`wip/archive/agents/S-0045.md`, Decisions), I-0033, I-0036.
