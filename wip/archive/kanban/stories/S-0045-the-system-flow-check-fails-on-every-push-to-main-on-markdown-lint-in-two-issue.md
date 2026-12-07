---
id: S-0045
type: story
nature: remediation
title: The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run
status: done
owner: alex
created: 2026-12-07T19:12:21Z
updated: 2026-12-07T20:18:40Z
transitions:
  - to: ready
    at: 2026-12-07T19:57:06Z
    by: alex
  - to: in-progress
    at: 2026-12-07T19:57:11Z
    by: agent-S-0045
  - to: review
    at: 2026-12-07T20:18:29Z
    by: agent-S-0045
  - to: done
    at: 2026-12-07T20:18:40Z
    by: alex
tags: [ci, scripts, docs]
topics: [ci, testing]
touches: [design/issues/I-0012-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md, design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md, design/issues/I-0033-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md, design/issues/summary.md, scripts/lint-md.sh, scripts/test-lint-md.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", design/tech/markdownlint.md, design/tech/README.md, docs/contributors/index.md, design/issues/I-0036-flai-writes-unlinted-text-into-design-issues-so-a-note-with-a-bare-url-fails.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1023
  priced_by: harness
  turns:
    - day: 2026-12-07
      ceremony: 1
      test_runs: 7
      work: 26
  models:
    - model: claude-sonnet-5-5
      input: 120
      output: 36451
      cache_read: 6563331
      cache_write: 190810
      cost: 1.7204
  strategic:
    - kind: orchestrator
      seconds: 123
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 59
          output: 482
          cache_read: 1792370
          cache_write: 240253
          cost: 1.3282
cost_of_delay:
  inputs:
    time_lost_per_cycle: 20m
    by: orchestrator
    at: 2026-12-07T19:16:53Z
  value: 50
  by: planner-S-0045
  at: 2026-12-07T19:17:30Z
forecast:
  duration: 21m
  delivery: 2026-12-07T20:24:00Z
  basis: "Its own forecast of 21m; 1st in the pull order with an in-progress limit of 4, with nothing ahead of it."
  by: flai
  at: 2026-12-07T19:44:22Z
finalized:
  by: alex
  at: 2026-12-07T19:44:15Z
---
# S-0045 The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run

## Goal

This story remediates [I-0033](../../../design/issues/I-0033-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md), "The system-flow check fails on every push to main on markdown lint in two issue files, so its later steps never run". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0033 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0033 is closed with `flai issue close I-0033 --reason` saying what fixed it

## Tasks
- T-0169 Clear the two markdown lint findings in I-0012 and I-0020
- T-0170 Make lint-md.sh run a pinned linter in Docker over the repository's own markdown, with a test that reproduces I-0033's findings
- T-0171 Lint markdown in test.sh and in the check job, and let the job's later steps run when the lint fails
- T-0172 Run the check job's steps on the branch and close I-0033

## Notes

### Planning

#### Proposed solution

| Cause | Fix | Task |
|---|---|---|
| Two instance lines in `design/issues` break MD037 and MD034 | Put the paths and the URL in backticks | T-0169 |
| A story's close-out runs `scripts/test.sh` alone, which lints no markdown, so a bad line first fails on main | `test.sh` runs `lint-md.sh` | T-0171 |
| `lint-md.sh` runs the newest linter through `npx`, and fails on `client-elixir/deps` in a checkout that has it | A pinned Docker image, the ignored folders excluded, and a test | T-0170 |
| The lint is the job's first step, so its failure skips the rest | The later steps run even when it fails | T-0171 |

Layers: T-0169 and T-0170, then T-0171, then T-0172.

On 2026-12-07 the two files I-0033 names held the only findings in the 522 files linted, with `markdownlint-cli2` 0.24.2.

#### Touches

| Touch | Source |
|---|---|
| The I-0012 and I-0020 files | Design: I-0033's instance, confirmed by a lint run |
| The I-0033 file, `design/issues/summary.md` | Criteria: the issue is closed |
| `scripts/lint-md.sh`, `scripts/test.sh`, `.github/workflows/system-flow-check.yml` | Layout: where the lint is run and where it is missing |
| `scripts/test-lint-md.sh` | Criteria: a test that reproduces the cause |
| `design/tech/markdownlint.md`, `design/tech/README.md` | Conventions: a pinned dependency is recorded |
| `scripts/README.md`, `docs/contributors/index.md` | Layout: they describe the scripts and `make lint-md` |

No folder touch. `flai touches suggest` refused to start with no path, and with these paths listed only files that changed with them and that this story does not change. No `after`: the story reads no other story's output. S-0043, in progress, changes `scripts/test.sh`, `scripts/README.md`, and the workflow too; a trial merge judges that.

#### Figures

- Forecast: `flai forecast` stands at 21m. Much of it is two runs of the whole `test.sh`, about 5 minutes each (I-0025).
- Cost of delay: `flai cod` stands at 50 USD a week, from 20m lost per week at 150 USD an hour. The orchestrator set that input on TH-0059.
