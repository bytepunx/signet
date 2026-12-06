---
id: T-0107
type: task
nature: remediation
title: Pass BSR_AUTH_TOKEN to the buf runs of release-client-rust.yml
status: done
parent: S-0028
owner: alex
created: 2026-11-29T13:33:23Z
updated: 2026-12-06T08:47:00Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:02Z
    by: agent-S-0028
  - to: in-progress
    at: 2026-12-06T08:31:02Z
    by: agent-S-0028
  - to: done
    at: 2026-12-06T08:47:00Z
    by: agent-S-0028
stream: S-0028
tags: [ci]
touches: [".github/workflows/release-client-rust.yml"]
usage:
  source: log
  seconds: 958
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 7
      output: 814
      cache_read: 508638
      cache_write: 11601
      cost: 0.1054
---
# T-0107 Pass BSR_AUTH_TOKEN to the buf runs of release-client-rust.yml

## Work

`release-client-rust.yml` is the one release workflow that generates stubs from the remote plugins with no `BUF_TOKEN` at all, so its `buf` runs are unauthenticated and can hit the rate limit as I-0006 describes. It waits for no other task.

- Add `BUF_TOKEN: ${{ secrets.BSR_AUTH_TOKEN }}` to the environment of the `Test` step, whose `scripts/test-client-rust.sh` calls `scripts/buf-generate.sh`, and of the `Generate stubs` step, which runs `buf generate`. Write it as `release-client-go.yml` does.
- Check the other workflows once more for a stub generation with no token. `release-client-typescript.yml` builds from committed stubs and needs none. The echo image builds of `smoke-images.yml` are out of scope: they need a Docker build secret, not an environment variable.

## Done when

- Both steps pass `BUF_TOKEN` from `secrets.BSR_AUTH_TOKEN`, and the workflow still parses as YAML.

## Notes
