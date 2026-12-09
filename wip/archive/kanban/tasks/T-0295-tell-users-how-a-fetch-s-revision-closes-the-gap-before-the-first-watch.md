---
id: T-0295
type: task
nature: remediation
title: Tell users how a fetch's revision closes the gap before the first watch
status: done
parent: S-0077
owner: alex
created: 2026-12-09T04:42:02Z
updated: 2026-12-09T05:26:50Z
transitions:
  - to: ready
    at: 2026-12-09T05:26:36Z
    by: agent-S-0077
  - to: in-progress
    at: 2026-12-09T05:26:37Z
    by: agent-S-0077
  - to: done
    at: 2026-12-09T05:26:50Z
    by: agent-S-0077
stream: S-0077
tags: [docs]
touches: [docs/users/index.md, server/docs/configuration.md]
after: [T-0288, T-0289, T-0290, T-0291, T-0292, T-0293, T-0294]
usage:
  source: log
  seconds: 13
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 9
      output: 1823
      cache_read: 495863
      cache_write: 12151
      cost: 0.1054
---
# T-0295 Tell users how a fetch's revision closes the gap before the first watch

## Work

In `docs/users/index.md`, under "Changes made while a watch is closed", remove the case of a change between the first fetch and the first open of the watch from what is not covered, and say how to cover it: pass the fetched bundle's `revision` to the watch or to the restart wait, with the option name of each client. Keep the cases that stay uncovered: a caller that replaces its watch with none to hand over, and a client or signet that predates the revision. In `server/docs/configuration.md`, say that `GetServiceBundle` returns the revision and what it equals. Link no line numbers.

Waits for T-0288 and the six client tasks: the docs name what they built, and must not describe an option before it exists.

## Done when

- Both documents describe the fetch's revision and name the option in each of the six clients.
- Neither names I-0052 as an open gap.
- `flai test` passes on the paths changed, the markdown lint among them.

## Notes
