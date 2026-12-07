---
id: T-0149
type: task
nature: remediation
title: Let the Rust release's cargo publish write to its target directory
status: cancelled
parent: S-0042
owner: alex
created: 2026-12-07T01:37:52Z
updated: 2026-12-07T01:47:39Z
transitions:
  - to: cancelled
    at: 2026-12-07T01:47:39Z
    by: agent-S-0042
stream: S-0042
tags: [client-rust, ci]
touches: [scripts/test-client-rust.sh, ".github/workflows/release-client-rust.yml"]
---
# T-0149 Let the Rust release's cargo publish write to its target directory

## Work

Run 47720037877 fails at `cargo publish` with `Permission denied (os error 13)` under `client-rust/target/package`. Docker creates the mount point of the `signet-client-rust-target` volume as root when `scripts/test-client-rust.sh` runs, and the host-side publish step then cannot write there. Either create `client-rust/target` as the calling user before `docker run`, or give the publish step its own `CARGO_TARGET_DIR`. Keep the pre-release path a dry run.

Waits for no task.

## Done when

- After `scripts/test-client-rust.sh` in a fresh checkout, the directory the publish step writes to is owned by the user who ran the script.
- `cargo publish --dry-run --allow-dirty` gets past packaging as that user, or the narrative says why it could not be run here.

## Notes
- 2026-12-07T01:47:39Z: moved to cancelled: duplicate of the story agent's tasks T-0156 to T-0160
