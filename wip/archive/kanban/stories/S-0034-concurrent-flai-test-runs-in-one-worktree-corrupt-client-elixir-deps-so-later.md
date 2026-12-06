---
id: S-0034
type: story
nature: improvement
title: Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile
status: done
owner: alex
created: 2026-11-06T08:37:57Z
updated: 2026-12-06T23:29:54Z
transitions:
  - to: ready
    at: 2026-12-06T22:16:46Z
    by: orchestrator
  - to: in-progress
    at: 2026-12-06T22:52:35Z
    by: agent-S-0034
  - to: review
    at: 2026-12-06T23:08:17Z
    by: agent-S-0034
  - to: done
    at: 2026-12-06T23:29:54Z
    by: alex
tags: [client-elixir, scripts]
touches: [scripts/test-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/publish-client-elixir.sh, scripts/elixir-lock.sh, scripts/test-elixir-lock.sh, scripts/test.sh, scripts/README.md, design/tech/elixir.md, ".github/workflows/ci.yml", design/issues/I-0028-integration-client-elixir-sh-and-publish-client-elixir-sh-fail-at-stub.md, design/issues/summary.md, design/issues/I-0012-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 1294
  priced_by: harness
  turns:
    - day: 2026-12-06
      hand_edits: 1
      work: 55
  models:
    - model: claude-sonnet-5-5
      input: 156
      output: 36736
      cache_read: 10007657
      cache_write: 191144
      cost: 2.0786
  strategic:
    - kind: orchestrator
      seconds: 25
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 14
          output: 115
          cache_read: 438188
          cache_write: 69093
          cost: 0.3363
cost_of_delay:
  inputs:
    time_lost_per_cycle: 10m
    by: flai
    at: 2026-11-06T08:37:57Z
  value: 25
  by: planner-S-0034
  at: 2026-12-06T08:31:29Z
forecast:
  duration: 90m
  delivery: 2026-12-07T04:53:00Z
  basis: "Its own forecast of 1h30m; 2nd in the pull order with an in-progress limit of 4, behind S-0022, S-0024, S-0025, S-0038 and S-0026."
  by: flai
  at: 2026-12-06T22:44:54Z
finalized:
  by: alex
  at: 2026-12-06T21:37:24Z
---
# S-0034 Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile

## Goal

This story remediates [I-0012](../../../design/issues/I-0012-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md), "Concurrent flai test runs in one worktree corrupt client-elixir/deps, so later runs fail in mix compile". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [x] The cause I-0012 describes no longer occurs, with a test that reproduces it where one fits
- [x] I-0012 is closed with `flai issue close I-0012 --reason` saying what fixed it

## Tasks
- T-0133 Add a per-worktree lock helper for the Elixir scripts, with a test that runs it concurrently
- T-0135 Hold the lock for the whole run of the three Elixir scripts
- T-0137 Document the Elixir run lock in the scripts README and the Elixir tech file

## Notes

Cost of delay inputs set by flai from I-0012. time_lost_per_cycle 10m: 10m per occurrence × 1 occurrence ÷ 1 cycle of 168h (first reported 2026-11-06T08:34:44Z, 0 days before this story; under one cycle counts as one).

### Planning

Proposed solution: serialize every run of the three Elixir scripts in one worktree with a lock, so a second run waits for the first instead of racing it on `client-elixir/deps`, `_build`, and `lib/gen`. The cause in I-0012 is that `scripts/test-client-elixir.sh`, `scripts/integration-client-elixir.sh`, and `scripts/publish-client-elixir.sh` each run `buf generate` and `mix deps.get` on host-mounted directories. Three runs started at once (S-0011, S-0035) fetched into the same `deps/`, and one left `deps/grpc` empty. Each path under a component makes `flai test` select the whole `scripts/test.sh` tier, which is outside this repository, so the scripts must be safe under concurrency.

- The lock is a portable `mkdir` lock under `.flai-cache/locks/` (gitignored), recording the holder's pid so a dead holder's lock is taken over. `flock` is not used because macOS does not ship it.
- I-0012's other suggestion, named Docker volumes for `deps` and `_build`, is not part of this story. Runs sharing one volume would race the same way, and the lock already removes the race. A volume per worktree would stop an interrupted run's half-fetched `deps/` from lingering. Offer that as a follow-up.
- The tier selection in `flai test` is flai's, not this repository's, and is not changed here.

Touches, none declared beforehand:

| Touch | Source |
|-------|--------|
| `scripts/test-client-elixir.sh`, `scripts/integration-client-elixir.sh`, `scripts/publish-client-elixir.sh` | design: the three scripts that share the `deps.get`; `flai touches suggest` on them confirms co-change with `scripts/README.md` and `scripts/test.sh` |
| `scripts/elixir-lock.sh`, `scripts/test-elixir-lock.sh` | layout: new files, a sourced lock helper and its test, following `scripts/ensure-client-elixir-image.sh` and `scripts/test-ensure-client-elixir-image.sh` |
| `scripts/test.sh` | co-change: it runs each component's test script and the helper tests, so the new test is added there |
| `scripts/README.md`, `design/tech/elixir.md` | co-change and design: the README lists each script, and the tech file says how the Elixir client is built and tested |

No folder touch is kept.

Figures:

- Forecast 90m, raised from flai's 2m. flai's figure multiplies a median of 32 s by size 2 and counts no touches, which does not cover a concurrency test or the close-out's test tier of about 17 minutes.
- Cost of delay 25 USD a week, as `flai cod` worked out from the operator's input of 10m of time lost per cycle at 150 USD an hour. It stands, and I left the input as it was.
- No `after`: the story reads no output of another story.
