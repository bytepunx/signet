---
id: T-0152
type: task
nature: remediation
title: Mount the repository in the Elixir publish and integration scripts, and close I-0028
status: cancelled
parent: S-0042
owner: alex
created: 2026-12-07T01:37:59Z
updated: 2026-12-07T01:47:39Z
transitions:
  - to: cancelled
    at: 2026-12-07T01:47:39Z
    by: agent-S-0042
stream: S-0042
tags: [client-elixir, scripts]
touches: [scripts/publish-client-elixir.sh, scripts/integration-client-elixir.sh, design/issues/I-0028-integration-client-elixir-sh-and-publish-client-elixir-sh-fail-at-stub.md, design/issues/summary.md]
---
# T-0152 Mount the repository in the Elixir publish and integration scripts, and close I-0028

## Work

Run 47720034464 fails at stub generation with `stat ../proto/proto: no such file or directory`, which I-0028 already records. Both scripts mount only `client-elixir/`, while `buf.gen.yaml` reads `../proto/proto`. Mount the repository and work in `client-elixir/`, as `scripts/test-client-elixir.sh` does. Close I-0028 with `flai issue close`.

Waits for no task.

## Done when

- `scripts/publish-client-elixir.sh --dry-run client-elixir/v0.2.1` exits 0 and lists the generated stubs among the package's files.
- `scripts/integration-client-elixir.sh` gets past stub generation.
- I-0028 is closed, naming the fix.

## Notes
- 2026-12-07T01:47:39Z: moved to cancelled: duplicate of the story agent's tasks T-0156 to T-0160
