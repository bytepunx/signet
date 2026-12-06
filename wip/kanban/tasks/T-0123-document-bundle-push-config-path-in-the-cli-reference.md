---
id: T-0123
type: task
nature: feature
title: Document bundle push --config-path in the CLI reference
status: done
parent: S-0037
owner: alex
created: 2026-12-06T08:24:41Z
updated: 2026-12-06T08:47:03Z
transitions:
  - to: ready
    at: 2026-12-06T08:47:02Z
    by: agent-S-0037
  - to: in-progress
    at: 2026-12-06T08:47:02Z
    by: agent-S-0037
  - to: done
    at: 2026-12-06T08:47:03Z
    by: agent-S-0037
stream: S-0037
tags: [server, docs]
touches: [server/docs/cli.md]
after: [T-0122]
usage:
  source: log
  seconds: 1
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 350
      cache_read: 152909
      cache_write: 2742
      cost: 0.0298
---
# T-0123 Document bundle push --config-path in the CLI reference

## Work

In the `signet bundle push` section of `server/docs/cli.md`: add `--config-path` to the usage line and the flag table (default empty, no config), describe it under "What it does" (steps 2 and 3 select `.yaml` files under `--secrets-path` and, when set, `--config-path`), and add an example that pushes config alone to a local signet, with the output as T-0122 prints it, including the configs line. Say that the section's title and intro no longer limit the command to SOPS secrets, that a push with no secrets succeeds when config is found, that config files follow `<config-path>/<namespace>/<service>.yaml`, and that pushing the same commit again stores nothing new.

Waits for T-0122, which fixes the flag's name, help text, and the output the example shows.

## Done when

- The flag, its default, the config-only example, and the idempotence are in `server/docs/cli.md`, and its front matter `updated` is bumped.
- The text matches `signet bundle push --help` as T-0122 leaves it.
- The markdown lint passes.

## Notes
