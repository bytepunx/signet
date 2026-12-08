---
id: T-0193
type: task
nature: improvement
title: "Pin I-0003's case in the image test: an unreachable registry does not stop a run whose image is current"
status: done
parent: S-0050
owner: alex
created: 2026-12-07T23:54:50Z
updated: 2026-12-08T01:19:41Z
transitions:
  - to: ready
    at: 2026-12-08T01:19:11Z
    by: agent-S-0050
  - to: in-progress
    at: 2026-12-08T01:19:11Z
    by: agent-S-0050
  - to: done
    at: 2026-12-08T01:19:41Z
    by: agent-S-0050
stream: S-0050
tags: [scripts]
touches: [scripts/test-ensure-client-elixir-image.sh]
usage:
  source: log
  seconds: 30
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 12
      output: 2838
      cache_read: 618210
      cache_write: 25853
      cost: 0.1907
---
# T-0193 Pin I-0003's case in the image test: an unreachable registry does not stop a run whose image is current

## Work

S-0021 already stops the build when the local image is current (`scripts/ensure-client-elixir-image.sh`). Do not change that script unless this task finds a defect in it.

- In `scripts/test-ensure-client-elixir-image.sh`, let the fake `docker` act as a host that cannot reach a registry: `build` and `pull` fail at once, with a message saying so. Fail rather than hang, so that a regression never stalls the suite.
- Add the case: the label matches and the registry is unreachable, the script exits 0 and calls neither `build` nor `pull`.
- Name I-0003 beside I-0002 in the header comment.

Waits for no task.

## Done when

- `scripts/test-ensure-client-elixir-image.sh` passes with the new case.
- The new case fails when the skip branch of `scripts/ensure-client-elixir-image.sh` is removed. Try it once and put the script back.

## Notes
