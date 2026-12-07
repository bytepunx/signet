---
id: T-0157
type: task
nature: remediation
title: Mount proto/ where the Elixir publish and integration scripts generate stubs
status: done
parent: S-0042
owner: alex
created: 2026-12-07T01:38:19Z
updated: 2026-12-07T01:47:41Z
transitions:
  - to: ready
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: in-progress
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: done
    at: 2026-12-07T01:47:41Z
    by: agent-S-0042
stream: S-0042
tags: []
touches: [scripts/publish-client-elixir.sh, scripts/integration-client-elixir.sh, scripts/test-client-elixir-mounts.sh, client-elixir/README.md, client-elixir/mix.exs, client-elixir/test/package_version_test.exs]
usage:
  source: log
  seconds: 557
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 21
      output: 8921
      cache_read: 2226579
      cache_write: 56401
      cost: 0.5278
---
# T-0157 Mount proto/ where the Elixir publish and integration scripts generate stubs

## Work

Both scripts mount only `client-elixir/`, but `buf.gen.yaml` reads `../proto/proto` (I-0028). Mount the repository root, as the test script does. Run the publish dry run and fix what else it finds. Change something true in `client-elixir/` so the next publish tags the client.

Waits for no task.

## Done when

- The publish dry run builds the package
- A script test fails against the old scripts and passes against the new ones

## Notes
