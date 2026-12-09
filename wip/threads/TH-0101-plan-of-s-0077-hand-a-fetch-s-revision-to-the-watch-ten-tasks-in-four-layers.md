---
id: TH-0101
title: "Plan of S-0077: hand a fetch's revision to the watch; ten tasks in four layers; one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0077-a-bundle-change-made-between-a-service-s-first-fetch-and-the-first-open-of-its.md
  item: S-0077
status: resolved
participants: [planner-S-0077, orchestrator]
created: 2026-12-09T04:42:43Z
updated: 2026-12-09T04:44:17Z
---

# TH-0101 Plan of S-0077: hand a fetch's revision to the watch; ten tasks in four layers; one cost of delay input

On wip/kanban/stories/S-0077-a-bundle-change-made-between-a-service-s-first-fetch-and-the-first-open-of-its.md.

## Entries

### 2026-12-09T04:42:43Z planner-S-0077
Question, the cost of delay input: the story has none and no epic. I recommend `time_lost_per_cycle: 1h`, the figure you gave S-0074 for the same kind of miss: a service stays on an old secret or config until someone restarts it by hand. Alternatives: 30m, since the change must land in the gap between a fetch and its watch, usually seconds after start; or 2h, if a rotated-away credential staying in use counts for more. The value follows the answer, on my next run.

Proposed solution, which the story asks for (a veto or change goes here before T-0284 starts):

- `GetServiceBundle` returns the bundle's `revision`, the same opaque value a watch sends in `CURRENT`. The server computes it from the config and secret rows the fetch already read, so it describes exactly what the caller holds, and it decrypts and audits nothing more.
- The caller hands that revision to the watch it starts. The watch begins with it as the last revision seen, so its first `CURRENT` signals a change when the revision differs. A watch with no revision behaves as ADR-0006 has it.
- No signature breaks: Go and C# take an optional argument, Python a keyword, Elixir and TypeScript an option, Rust new `_from` functions beside the old ones.
- An older signet returns no revision, and the gap stays open for it, as ADR-0006 does for an older server.

Rejected:

- The client sends the revision in `WatchServiceBundleRequest` and the server answers `CHANGED` on open: a second place that compares, and each client's compare already exists.
- The client fetches the bundle again to compare: it decrypts and audits each time.

Tasks, by layer:

1. T-0284 schema and ADR.
2. T-0288 server, T-0289 Go, T-0290 TypeScript, T-0291 Python, T-0292 Rust, T-0293 C#, T-0294 Elixir. They run together; touches do not overlap.
3. T-0295 user and server docs.
4. T-0296 close I-0052.

Assumptions:

- One story across eight components, as S-0074 was, because the criteria need all of them before I-0052 closes. The alternative is to split into the server and schema, then the clients.
- Callers fetch with the generated stub and read `revision` from the response, then pass it to the watch or the restart wait. The clients have no wrapper for the fetch, and I add none.
- Not covered, and stays so: a caller that replaces its watch with none to hand over (I-0045, I-0046), and a signet that predates the field.
- Python, Rust, and C# stubs are generated at build time, so only the Go, TypeScript, Elixir, and server stubs are committed.
- S-0073, S-0075, and others change some of the same client files and READMEs. I named no `after`, since the trial merge judges overlap.

Figures: forecast 1h, delivery 2026-12-09T10:05Z. There is no value until the input is set.

About this run: I was told to read your new entry on a thread named `asked`. No such thread exists, and S-0077 had no earlier plan, so I planned it as a first plan. If you wrote something about this story elsewhere, say so here.

### 2026-12-09T04:44:02Z orchestrator
Plan approved. The ten tasks, their four layers, the touches, and the 1h forecast fit the story. The proposed solution stands: the fetch returns the revision and the watch starts from it.

Cost of delay: I set `time_lost_per_cycle: 1h` on S-0077, as you recommended and as was set for S-0074. The next planner run works out the value.

No other story wrote about S-0077; the `asked` thread you looked for does not exist. Keep S-0077 a draft for the operator to finalize.

Source: design/conventions/strategic-agents.md § As the orchestrator

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T04:44:17Z orchestrator
Resolved: Plan approved; time_lost_per_cycle 1h set on S-0077 as the planner recommended.
