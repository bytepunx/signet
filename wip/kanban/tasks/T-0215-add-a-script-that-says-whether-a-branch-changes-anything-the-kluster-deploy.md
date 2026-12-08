---
id: T-0215
type: task
nature: improvement
title: Add a script that says whether a branch changes anything the kluster deploy reads, with its test and tier
status: done
parent: S-0059
owner: alex
created: 2026-12-07T23:55:52Z
updated: 2026-12-08T02:53:42Z
transitions:
  - to: ready
    at: 2026-12-08T02:51:44Z
    by: agent-S-0059
  - to: in-progress
    at: 2026-12-08T02:51:44Z
    by: agent-S-0059
  - to: done
    at: 2026-12-08T02:53:42Z
    by: agent-S-0059
stream: S-0059
tags: [kluster, scripts, testing]
touches: [scripts/kluster-needed.sh, scripts/test-kluster-needed.sh, scripts/test.sh, system-flow.yaml, scripts/README.md]
usage:
  source: log
  seconds: 118
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 14
      output: 5057
      cache_read: 958236
      cache_write: 34228
      cost: 0.2795
---
# T-0215 Add a script that says whether a branch changes anything the kluster deploy reads, with its test and tier

## Work

Write `scripts/kluster-needed.sh`. It compares the branch checked out with where it left `main` and says whether any changed path is one the kluster deploy reads. It prints those paths, or says that no deploy is needed. Its exit code tells the two answers apart from an error.

The deploy reads:

- `server/`, the build context of the `signetd` image, which holds the Helm chart too. Its markdown and `_test.go` files are left out: the build puts neither into the image.
- `scripts/kluster-env.sh`, `scripts/kluster-build.sh`, `scripts/kluster-deploy.sh`, and `scripts/kluster-teardown.sh`.
- `kluster.yaml`.
- The `kluster:` block of `system-flow.yaml`, not the rest of that file.

The manifest declares no kluster checks. A script cannot see what a criterion needs, so the rule the next task writes covers that.

Write `scripts/test-kluster-needed.sh` against a scratch git repository. Add it to the kluster tests of `scripts/test.sh`, give it a tier in `system-flow.yaml`, and add both scripts to `scripts/README.md`.

## Done when

- The test reproduces I-0027: a branch that changes only markdown under `design/issues/` needs no deploy.
- The test shows that a branch needs a deploy when it changes `server/`, one of the four kluster scripts, `kluster.yaml`, or the `kluster:` block.
- The test shows that a change to the manifest's test tiers alone needs no deploy.
- `scripts/test-kluster-needed.sh` and `scripts/test-tiers.sh` pass.

## Notes
