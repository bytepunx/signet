---
id: E-0004
type: epic
nature: remediation
title: Every signet release publishes its server, chart, and all six clients, and consumers can pin them
status: done
owner: alex
created: 2026-11-29T13:34:43Z
updated: 2026-12-06T22:44:53Z
transitions:
  - to: ready
    at: 2026-12-06T08:30:45Z
    by: alex
  - to: in-progress
    at: 2026-12-06T08:30:49Z
    by: agent-S-0028
  - to: review
    at: 2026-12-06T22:38:12Z
    by: agent-S-0023
  - to: done
    at: 2026-12-06T22:44:53Z
    by: alex
tags: []
topics: [release]
usage:
  source: sum
  seconds: 9218
  priced_by: harness
  turns:
    - day: 2026-12-06
      ceremony: 10
      hand_edits: 3
      work: 534
  models:
    - model: claude-sonnet-5-5
      input: 1276
      output: 194907
      cache_read: 102229703
      cache_write: 1902905
      cost: 19.079
  strategic:
    - kind: planner
      seconds: 425
      estimated: true
      models:
        - model: claude-haiku-5-5
          input: 74
          output: 11313
          cache_read: 2257047
          cache_write: 190539
          cost: 0.0938
        - model: claude-sonnet-5-5
          input: 317
          output: 61116
          cache_read: 15717500
          cache_write: 796931
          cost: 6.8155
    - kind: orchestrator
      seconds: 273
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 198
          output: 1536
          cache_read: 5427286
          cache_write: 1109990
          cost: 4.4958
cost_of_delay:
  inputs:
    time_lost_per_cycle: 2h
    by: alex
    at: 2026-11-29T13:34:43Z
---
# E-0004 Every signet release publishes its server, chart, and all six clients, and consumers can pin them

## Outcome

A project that deploys signet pins one server and chart version and one client version per language, and each of those exists where its package manager looks. Today the server and chart release cleanly (`server/v0.11.3`), but the client releases of 2026-11-06 failed for Rust, TypeScript, Python, C#, and Elixir: npm's newest `@bytepunx/signet-client` is 0.9.0 while the tag `client-typescript/v0.10.0` exists, and only Go v0.8.0 published.

The epic is done when:

- Each client's newest tag is published to its registry (npm, crates.io, PyPI, NuGet, Hex, the Go proxy), and a failed publish fails loud and can be run again for the same tag.
- CI and the release workflows authenticate to the BSR with the secret the repository holds, so stub generation does not hit the anonymous rate limit (I-0005, I-0006, I-0007; S-0023, S-0027, S-0028).
- A release tag is always on the main branch, so its workflow runs (I-0011, S-0033).
- The restart lock releases when a client half-closes its stream, so Node and Go services need no bounded-release workaround (I-0018, S-0036).
- The smoke-test images publish under this repository's packages (I-0013).
- The installation guide states which server, chart, and client versions work together, for a consumer such as authstar to pin.

## Stories
- S-0023 The BSR rate limit (resource_exhausted: too many requests) fails the buf generate in the client test tiers during the close-out
- S-0027 BSR rate limit fails stub generation in the whole-suite test tier when BUF_TOKEN is not set
- S-0028 ci.yml passes secrets.BUF_TOKEN, but the secret set on signet is BSR_AUTH_TOKEN, so BSR calls run unauthenticated and hit the rate limit
- S-0033 flai release --pending tagged server/v0.11.1 on a commit that is on no branch, so no release workflow ran
- S-0036 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves

## Notes

- Survey of 2026-11-29 (operator's managing session). This is the signet half of authstar's E-0007, whose guide installs signet at a pinned chart version as a prerequisite.
- S-0023, S-0027, S-0028, S-0033, and S-0036 already exist as backlog drafts; the planner should take them into this epic rather than draft them again, and say whether S-0023 and S-0027 are one cause with S-0028.
- Stale pins outside this repository, to name in the guide: `deploy` pins the signet chart at 0.10.4, kluster leaves it unpinned, xeno-emporia is on signet-client ^0.7.0.
- The drafts about flai itself (S-0022, S-0024, S-0025, S-0026, S-0030, S-0034) are not part of this epic.
- 2026-12-06T08:30:45Z: moved to ready: follows S-0028, which moved to ready
- 2026-12-06T08:30:49Z: moved to in-progress: follows S-0028, which moved to in-progress
- 2026-12-06T22:38:12Z: moved to review: follows S-0023, which moved to review
- 2026-12-06T22:44:53Z: moved to done: follows S-0023, which moved to done
