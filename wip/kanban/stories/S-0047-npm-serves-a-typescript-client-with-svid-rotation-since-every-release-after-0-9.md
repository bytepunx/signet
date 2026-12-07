---
id: S-0047
type: story
nature: remediation
title: npm serves a TypeScript client with SVID rotation, since every release after 0.9.0 failed at the upload
status: backlog
owner: alex
created: 2026-12-07T21:21:23Z
updated: 2026-12-07T21:24:09Z
transitions: []
tags: [client-typescript]
topics: [release]
touches: [design/issues/I-0039-client-typescript-releases-fail-with-e404-at-npm-publish-so-npm-still-serves-0.md, design/issues/summary.md, docs/operators/release.md]
after: [S-0044]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: sum
  seconds: 0
  models: []
  strategic:
    - kind: planner
      seconds: 124
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 62
          output: 13925
          cache_read: 3801243
          cache_write: 108819
          cost: 1.2588
    - kind: orchestrator
      seconds: 67
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 40
          output: 329
          cache_read: 1199204
          cache_write: 166732
          cost: 0.8856
draft: true
cost_of_delay:
  inputs:
    time_lost_per_cycle: 30m
    by: orchestrator
    at: 2026-12-07T21:24:00Z
  value: 75
  by: planner-S-0047
  at: 2026-12-07T21:24:09Z
forecast:
  duration: 10m
  delivery: 2026-12-07T22:16:00Z
  basis: "flai's figure: 114 s per unit of size over 3 small remediation stories, times 5. The delivery holds only if the operator accepts S-0044, publishes, and readies this story in time."
  by: planner-S-0047
  at: 2026-12-07T21:23:20Z
---
# S-0047 npm serves a TypeScript client with SVID rotation, since every release after 0.9.0 failed at the upload

## Goal

Get S-0044's SVID rotation to users of `@bytepunx/signet-client`. npm still serves 0.9.0: the releases 0.10.0, 0.10.1, and 0.10.2 got `E404` at the upload ([I-0039](../../../design/issues/I-0039-client-typescript-releases-fail-with-e404-at-npm-publish-so-npm-still-serves-0.md)).

## Acceptance criteria

- [ ] npm serves a version of `@bytepunx/signet-client` that holds S-0044's change
- [ ] I-0039 is closed, saying what fixed the upload

## Tasks
- T-0178 Check that npm serves a version of the TypeScript client that holds S-0044's change
- T-0179 Close I-0039 saying what fixed the npm upload

## Notes

`after: S-0044`: this story reads the release that publishes S-0044's change, so S-0044 must be accepted first.

Make this story ready only once the operator has published after accepting S-0044. A publish tags only accepted work (I-0034).

Before that publish, the operator registers the trusted publisher on npmjs.com for `@bytepunx/signet-client`: repository `bytepunx/signet`, workflow `release-client-typescript.yml`, no environment. Re-running run 47910130060 then shows whether the setup works, by publishing 0.10.2. The missing publisher is the likely cause, not a confirmed one.

Agreed with the operator on TH-0063.

### Planning

Touches, none declared before. No folder touch.

| Touch | From |
|-------|------|
| `design/issues/I-0039-client-typescript-releases-fail-with-e404-at-npm-publish-so-npm-still-serves-0.md` | criterion 2; S-0044's branch adds the file |
| `design/issues/summary.md` | layout; `flai issue close` rewrites it |
| `docs/operators/release.md` | design; it names the cause of `E404` on npm, and changes only if the confirmed cause differs |

Left out what `flai touches suggest` listed by co-change: the files under `client-typescript/`, `scripts/`, and `.github/workflows/`. This story changes no code or workflow, and a change under `client-typescript/` would cut another release.

`after: S-0044`: this story reads, on main, the client change S-0044 writes, which the published package must hold, and I-0039, which S-0044 records.

Forecast: 10m stands as `flai forecast` gave it, with the three touches counted. The work is two short tasks and one close-out. The delivery is flai's play of the pull order, which cannot see the operator's steps: accept S-0044, publish, finalize, and ready.

Cost of delay: 75 USD a week stands as `flai cod` gave it, from `time_lost_per_cycle: 30m` at 150 USD an hour. The orchestrator set that input on TH-0064.

State read while planning, 2026-12-07: npm's latest is 0.9.0, and the newest run of the release workflow, 47910130060, still shows failure.
