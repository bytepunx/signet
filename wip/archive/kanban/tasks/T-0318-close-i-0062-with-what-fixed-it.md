---
id: T-0318
type: task
nature: remediation
title: Close I-0062 with what fixed it
status: done
parent: S-0087
owner: alex
created: 2026-12-10T21:54:16Z
updated: 2026-12-10T22:13:59Z
transitions:
  - to: ready
    at: 2026-12-10T22:13:55Z
    by: agent-S-0087
  - to: in-progress
    at: 2026-12-10T22:13:55Z
    by: agent-S-0087
  - to: done
    at: 2026-12-10T22:13:59Z
    by: agent-S-0087
stream: S-0087
tags: [client-go, client-typescript, client-csharp]
touches: [design/issues/I-0062-the-go-typescript-and-c-clients-wait-for-restart-leaves-its-bundle-watch.md, design/issues/summary.md]
after: [T-0314, T-0316, T-0317]
usage:
  source: log
  seconds: 4
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 3
      output: 998
      cache_read: 151287
      cache_write: 6599
      cost: 0.0474
---
# T-0318 Close I-0062 with what fixed it

## Work

Waits for T-0314, T-0316, and T-0317, because the close reason says what fixed the cause in each client.

- Close I-0062 in the story's worktree with `flai issue close I-0062 --reason`, naming for each of the three clients the cancel the wait now gives its watch and the test that reproduces the cause.
- Check the story's two criteria against the diff and tick each that holds.

## Done when

- I-0062 is closed with that reason.
- `design/issues/summary.md` shows it closed.
- `flai check --strict` reports nothing on what the task changed.

## Notes
