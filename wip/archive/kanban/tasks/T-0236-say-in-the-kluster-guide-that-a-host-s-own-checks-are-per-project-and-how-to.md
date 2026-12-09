---
id: T-0236
type: task
nature: remediation
title: Say in the kluster guide that a host's own checks are per project and how to see which apply
status: done
parent: S-0067
owner: alex
created: 2026-12-09T00:38:54Z
updated: 2026-12-09T00:43:08Z
transitions:
  - to: ready
    at: 2026-12-09T00:42:48Z
    by: agent-S-0067
  - to: in-progress
    at: 2026-12-09T00:42:48Z
    by: agent-S-0067
  - to: done
    at: 2026-12-09T00:43:08Z
    by: agent-S-0067
stream: S-0067
tags: [kluster, documentation]
touches: [docs/operators/kluster.md]
usage:
  source: log
  seconds: 20
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 2
      output: 286
      cache_read: 126441
      cache_write: 3356
      cost: 0.0289
---
# T-0236 Say in the kluster guide that a host's own checks are per project and how to see which apply

## Work

First layer: it waits for no task.

In `docs/operators/kluster.md`, under "When flai runs the checks", the guide says that a host's own list replaces the manifest's. Add to that:

- The host's list belongs to one project, and replaces that project's manifest list alone.
- `flai serve checks show` says which list applies.
- A host-wide list left from an older flai reaches no project, and every checks run on the host is refused until it is moved or cleared.

Check each statement against `flai serve checks --help` before writing it. Bump the page's `updated` date.

## Done when

- The section says the three things above, and they agree with `flai serve checks --help`.
- The markdown lint passes on the page.

## Notes
