---
id: S-0043
type: story
nature: remediation
title: Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied
status: ready
owner: alex
created: 2026-12-07T01:57:47Z
updated: 2026-12-07T04:40:09Z
transitions:
  - to: ready
    at: 2026-12-07T04:40:09Z
    by: alex
tags: []
touches: [scripts/test-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/publish-client-elixir.sh, scripts/elixir-container.sh, scripts/test-client-elixir-mounts.sh, scripts/test-server.sh, scripts/test-server-mounts.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", ".github/workflows/ci.yml", design/tech/elixir.md, design/issues/I-0017-test-scripts-that-run-docker-leave-root-owned-files-in-the-story-worktree-so.md, design/issues/summary.md]
after: [S-0042]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: planner
      seconds: 273
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 18
          output: 29045
          cache_read: 419155
          cache_write: 87042
          cost: 0.0296
        - model: claude-sonnet-5-5
          input: 70
          output: 21027
          cache_read: 4446038
          cache_write: 108366
          cost: 1.6689
    - kind: orchestrator
      seconds: 63
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 41
          output: 291
          cache_read: 1021845
          cache_write: 161756
          cost: 0.7761
cost_of_delay:
  inputs:
    time_lost_per_cycle: 20m
    by: flai
    at: 2026-12-07T01:57:47Z
  value: 50
  by: planner-S-0043
  at: 2026-12-07T02:11:17Z
forecast:
  duration: 35m
  delivery: 2026-12-07T02:57:00Z
  basis: "flai forecast gave 28m from 7 done remediation stories, plus 7m for the real Docker runs of the full suite and Hex under a non-root user; delivery assumes S-0042 is accepted and this story finalized and pulled at once."
  by: planner-S-0043
  at: 2026-12-07T02:11:58Z
finalized:
  by: alex
  at: 2026-12-07T04:40:08Z
---
# S-0043 Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied

## Goal

This story remediates [I-0017](../../../design/issues/I-0017-test-scripts-that-run-docker-leave-root-owned-files-in-the-story-worktree-so.md), "Test scripts that run Docker leave root-owned files in the story worktree, so flai accept fails at git worktree remove with Permission denied". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0017 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0017 is closed with `flai issue close I-0017 --reason` saying what fixed it

## Tasks
- T-0161 Run the Elixir client's containers as the caller, with a fake-docker test of it
- T-0162 Keep the server test's build output out of the checkout, with a fake-docker test of it
- T-0163 Wire the ownership tests into test.sh and CI, and correct the docs that say the containers write as root
- T-0164 Prove a full run leaves the worktree the caller's, and close I-0017

## Notes

Cost of delay inputs set by flai from I-0017. time_lost_per_cycle 20m carried over from I-0017's Impact section. Its Impact time_lost_per_cycle was taken rather than the 6m derived from its cost and count.

### Planning

#### Proposed solution

| Left root-owned | Written by | Fix |
|---|---|---|
| `client-elixir/deps`, `_build`, `lib/gen` | The Elixir test, integration, and publish scripts | Run the containers as the caller, and take back what earlier runs left |
| `server/bin` | `make build` in `test-server.sh` | Build outside the mounted folder; the containers stay root and keep their cache volumes |
| `client-rust/target`, `Cargo.lock` | `test-client-rust.sh` | Fixed by S-0042; T-0164 checks it |

A `chown` at the end of each script, the other fix I-0017 names, is not proposed: a run that is killed would skip it.

#### After

S-0042: this story reads what S-0042 writes. That is the `/repo` mount in `integration-client-elixir.sh` and `publish-client-elixir.sh`, the fake `docker` in `test-client-elixir-mounts.sh`, the pattern of `test-client-rust-mounts.sh`, the CI step that runs them, and the second instance of I-0017.

#### Touches

None were declared. No folder touch is kept.

| Touch | From |
|---|---|
| `scripts/test-client-elixir.sh`, `scripts/test-server.sh` | design: I-0017's first instance |
| `scripts/integration-client-elixir.sh`, `scripts/publish-client-elixir.sh` | design: I-0017's second instance, on S-0042's branch |
| `scripts/elixir-container.sh`, `scripts/test-server-mounts.sh` | layout: new files |
| `scripts/test-client-elixir-mounts.sh` | layout: S-0042's test of the same scripts |
| `scripts/test.sh`, `scripts/README.md` | co-change |
| `.github/workflows/system-flow-check.yml`, `.github/workflows/ci.yml` | layout: where S-0042 runs the mounts tests, and the path filters |
| `design/tech/elixir.md` | design: it says the container writes as root |
| `design/issues/I-0017-...md`, `design/issues/summary.md` | criterion 2 |

`client-elixir/buf.gen.yaml`, which `flai touches suggest` listed, needs no change.

#### Figures

- Forecast: 35m. `flai forecast` gave 28m, from 102 s per unit of size over 7 done remediation stories. 7m is added for the real Docker runs of the full suite and for Hex under a non-root user.
- Delivery: 2026-12-07T02:57:00Z, 7m after `flai forecast`'s figure. It assumes S-0042 is accepted and this story is finalized and pulled at once.
- Cost of delay: 50 USD a week, as `flai cod` gave it: 20m lost a week at 150 USD an hour. It stands unadjusted.
