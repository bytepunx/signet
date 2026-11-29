---
id: E-0004
type: epic
nature: remediation
title: Every signet release publishes its server, chart, and all six clients, and consumers can pin them
status: backlog
owner: alex
created: 2026-11-29T13:34:43Z
updated: 2026-11-29T13:34:43Z
transitions: []
tags: []
topics: [release]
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

## Notes

- Survey of 2026-11-29 (operator's managing session). This is the signet half of authstar's E-0007, whose guide installs signet at a pinned chart version as a prerequisite.
- S-0023, S-0027, S-0028, S-0033, and S-0036 already exist as backlog drafts; the planner should take them into this epic rather than draft them again, and say whether S-0023 and S-0027 are one cause with S-0028.
- Stale pins outside this repository, to name in the guide: `deploy` pins the signet chart at 0.10.4, kluster leaves it unpinned, xeno-emporia is on signet-client ^0.7.0.
- The drafts about flai itself (S-0022, S-0024, S-0025, S-0026, S-0030, S-0034) are not part of this epic.
