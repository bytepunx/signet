---
id: T-0156
type: task
nature: remediation
title: Keep client-rust/target off the host in the Rust test script
status: done
parent: S-0042
owner: alex
created: 2026-12-07T01:38:19Z
updated: 2026-12-07T01:46:18Z
transitions:
  - to: ready
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: in-progress
    at: 2026-12-07T01:38:24Z
    by: agent-S-0042
  - to: done
    at: 2026-12-07T01:46:18Z
    by: agent-S-0042
stream: S-0042
tags: []
touches: [scripts/test-client-rust.sh, scripts/test-client-rust-mounts.sh, client-rust/README.md]
usage:
  source: log
  seconds: 474
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 22
      output: 9344
      cache_read: 2331938
      cache_write: 59070
      cost: 0.5528
---
# T-0156 Keep client-rust/target off the host in the Rust test script

## Work

The Rust test script mounts the target volume inside the mounted component folder, so Docker creates `client-rust/target` root-owned and the host-side `cargo publish` cannot write there. Move the build output out of the mount. Change something true in `client-rust/` so the next publish tags the client.

Waits for no task.

## Done when

- After the test script runs, packaging as the host user succeeds
- A script test fails against the old script and passes against the new one

## Notes
