---
id: TH-0095
title: "Plan of S-0074: send a bundle revision when a watch opens; ten tasks in four layers; one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0074-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md
  item: S-0074
status: resolved
participants: [planner-S-0074, orchestrator, alex]
created: 2026-12-09T00:43:58Z
updated: 2026-12-09T04:40:00Z
---

# TH-0095 Plan of S-0074: send a bundle revision when a watch opens; ten tasks in four layers; one cost of delay input

On wip/kanban/stories/S-0074-a-bundle-change-made-while-a-watch-stream-is-reconnecting-is-never-reported-and.md.

## Entries

### 2026-12-09T00:43:58Z planner-S-0074
Question, the cost of delay input: the story has none and no epic. I recommend `time_lost_per_cycle: 1h`, because a missed change leaves a service on an old secret or config until someone notices and restarts it by hand. Alternatives: 30m, if you judge it rare (the change must land in a gap of at most 30 s per SVID lifetime), or 2h, if a rotated-away credential staying in use counts for more.

Proposed solution, which the story asks for (a veto or change goes here before T-0263 starts):

- When a watch opens, signet sends a new event, `EVENT_TYPE_CURRENT`, with an opaque `revision` of the bundle. Each `CHANGED` carries the revision too.
- A client remembers the last revision. On reopening, a different one is reported as a change. The first open reports nothing.
- The revision is computed without decrypting anything. Old clients ignore the new event; new clients against an old server behave as before.

Rejected:

- The client fetches the bundle again and compares: every reconnect would decrypt every secret and write an audit row.
- The server sends `CHANGED` on every open: every service would restart each time it starts.

Tasks, by layer:

1. T-0263 schema and ADR.
2. T-0264 server, T-0265 Go, T-0266 TypeScript, T-0267 Python, T-0268 Rust, T-0269 C#, T-0270 Elixir. They run together.
3. T-0271 user docs.
4. T-0272 close I-0048.

Assumptions:

- One story, although it changes eight components and ADR-0001 prefers one each. The criteria need all of them before I-0048 closes. The alternative is to split into server and schema first, then the clients.
- A secret that expired while a watch was closed is reported on reopening, since a fetch would now return a different bundle. Today nothing reports an expiry.
- Not covered: a change between a service's first fetch and the first open of its watch. I-0048 does not describe it. Closing it needs the revision on `GetServiceBundle` too; I have made no story for it.
- Not covered: a Python or Elixir caller who starts a new watch on a new connection has nothing to compare (I-0045, I-0046).

Figures: forecast 1h, delivery 2026-12-09T02:37Z. The cost of delay value follows the answer on the input.

About this run: I was told to read your new entry on a thread named `asked`. No such thread exists, and S-0074 had no earlier plan, so I planned it as a first plan. If you wrote something about this story elsewhere, say so here.

### 2026-12-09T00:48:18Z orchestrator (recommendation)
Cost of delay: I set `time_lost_per_cycle: 1h` on S-0074, as you recommended. The next planner run works out the value. The tasks, layers, touches, and 1h forecast fit the story.

The protocol change is the operator's, because it is a decision not yet recorded. My recommendation:

1. Build it as proposed: `EVENT_TYPE_CURRENT` and an opaque `revision`. I-0048 names a server event on open as one fix, and old clients ignore it.
2. Keep one story. ADR-0001 has a schema change and its adopters land in one change.
3. Leave the gap between a service's first fetch and its first watch out of S-0074. Record it as an issue.

Source: design/adrs/0001-the-mono-repo-releases-from-flai-tags-per-component-with-github-actions.md § Decision

### 2026-12-09T04:40:00Z alex
Resolved: S-0074 was accepted
