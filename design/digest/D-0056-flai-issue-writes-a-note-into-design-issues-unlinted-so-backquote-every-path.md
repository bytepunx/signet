---
id: D-0056
title: "`flai issue` writes a note into `design/issues` unlinted, so backquote every path and URL in it or the markdown lint in `scripts/test.sh` fails"
kind: cause
sources: [S-0045, I-0033, I-0036, S-0046, TH-0062]
topics: [flai, issues, testing, ci]
paths: [design/issues, scripts/lint-md.sh, scripts/test-lint-md.sh, scripts/test.sh]
date: 2026-12-07
status: absorbed
absorbed_by: "design/tech/markdownlint.md#why"
asked_again: []
cited: [S-0046]
---

# D-0056 `flai issue` writes a note into `design/issues` unlinted, so backquote every path and URL in it or the markdown lint in `scripts/test.sh` fails

**The title's advice is out of date.** S-0046 changed `scripts/lint-md.sh` to leave out the files flai writes in `design/issues`, `I-*.md` and `summary.md`. An issue note no longer needs backquotes to pass the lint.

The cause stands: flai lints what it writes under `wip/` only. The system-flow check had failed on every push to `main` on MD037 in I-0012 and MD034, a bare URL, in I-0020. S-0045 then made `scripts/test.sh` run the lint, and I-0036 recorded what could still reach `main`.

The planner put the solution to the operator on TH-0062. The operator finalized S-0046 without naming another, and accepted it. Those files now get no markdown lint, hand edits included. `design/issues/README.md` is still linted. The flai fix belongs to system-flow and is the operator's to record there.

Sources: S-0045 (`wip/archive/agents/S-0045.md`, Decisions); I-0033; I-0036; S-0046 (`wip/archive/agents/S-0046.md`, Decisions); TH-0062.
