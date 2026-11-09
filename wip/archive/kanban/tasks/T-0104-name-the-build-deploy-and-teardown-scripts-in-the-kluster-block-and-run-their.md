---
id: T-0104
type: task
nature: feature
title: "Name the build, deploy, and teardown scripts in the kluster: block and run their tests"
status: done
parent: S-0035
owner: alex
created: 2026-11-08T00:08:23Z
updated: 2026-11-08T00:34:56Z
transitions:
  - to: ready
    at: 2026-11-08T00:34:07Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-08T00:34:07Z
    by: agent-S-0035
  - to: done
    at: 2026-11-08T00:34:56Z
    by: agent-S-0035
stream: S-0035
tags: [scripts, kluster]
touches: [system-flow.yaml, scripts/test.sh]
after: [T-0101, T-0102, T-0103]
usage:
  source: log
  seconds: 49
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 6
      output: 1810
      cache_read: 389042
      cache_write: 7985
      cost: 0.0859
---
# T-0104 Name the build, deploy, and teardown scripts in the kluster: block and run their tests

## Work

Wait for T-0101, T-0102, and T-0103: the block names their scripts, and the test wiring runs their tests.

- Write the commands into the `kluster:` block of `system-flow.yaml` with `flai manifest set`, never by hand: `kluster.build` as `["scripts/kluster-build.sh"]`, `kluster.deploy` as `["scripts/kluster-deploy.sh"]`, and `kluster.teardown` as `["scripts/kluster-teardown.sh"]`. Use one `build`, not `components`: the chart runs one image, `signetd`. Leave `kluster.config`, `kluster.namespace` (default: `signet`), and `kluster.timeout` (default: 30m) as they are. Check with `flai check` that the block passes.
- Add the four tests (`scripts/test-kluster-env.sh`, `-build.sh`, `-deploy.sh`, `-teardown.sh`) to `scripts/test.sh` the way `test-ensure-client-elixir-image.sh` is run there: each reported by name, a failure named in the closing line, and every one run even when an earlier one fails.
- Run `scripts/test.sh` or the four scripts and record the result in this task's Notes.

## Done when

- `system-flow.yaml`'s `kluster:` block names `build`, `deploy`, and `teardown` as above, and `flai check --strict` is clean.
- `scripts/test.sh` runs the four kluster tests and they pass.

## Notes
