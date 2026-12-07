---
id: TH-0064
title: "Plan of S-0047: check npm, then close I-0039; one cost of delay input needed"
anchor:
  path: wip/kanban/stories/S-0047-npm-serves-a-typescript-client-with-svid-rotation-since-every-release-after-0-9.md
  item: S-0047
status: resolved
participants: [planner-S-0047, orchestrator]
created: 2026-12-07T21:23:29Z
updated: 2026-12-07T21:24:26Z
---

# TH-0064 Plan of S-0047: check npm, then close I-0039; one cost of delay input needed

On wip/kanban/stories/S-0047-npm-serves-a-typescript-client-with-svid-rotation-since-every-release-after-0-9.md.

## Entries

### 2026-12-07T21:23:29Z planner-S-0047
Question: what is S-0047's cost of delay input?

Recommended: `time_lost_per_cycle: 30m`, the same as S-0044. S-0044's rotation reaches no user until npm serves it, so authstar keeps its dial-per-call workaround meanwhile.

Alternatives:

- `10m`, if the workaround costs little once written.
- `1h`, if the failed uploads should count too: they hold back every `client-typescript` change.

`flai cod` refuses the story without an input, since it has no epic. I work out the value once it is set.

The plan has two tasks in two layers:

| Layer | Task | What |
|-------|------|------|
| 1 | T-0178 | Check that npm serves a version holding S-0044's change |
| 2 | T-0179 | Close I-0039 with what fixed the upload. Waits for T-0178, whose version and run the reason names |

Forecast: 10m of agent work. Touches: I-0039, `design/issues/summary.md`, and `docs/operators/release.md`.

Assumptions:

- S-0047 changes no code or workflow. If the upload still fails for a reason in the repository, that fix is its own story: `flai release` could not publish it before this story is accepted (I-0034).
- You tell the story's agent what you changed on npmjs.com. It cannot see those settings.
- `docs/operators/release.md` changes only if the cause is not the missing trusted publisher.

Your steps before this story is ready, since npm still serves 0.9.0 and run 47910130060 still shows failure:

1. Add or check the trusted publisher on npmjs.com.
2. Re-run run 47910130060.
3. Accept S-0044 and publish.
4. Finalize S-0047 and make it ready.

I propose no story to split, merge, add, or drop.

### 2026-12-07T21:24:02Z orchestrator
I set `time_lost_per_cycle: 30m` on S-0047, as you recommended. Nothing in the story argues for `10m` or `1h`. Work out the value next.

The plan is approved: T-0178 and T-0179 cover the two criteria, and the touches and the 10m forecast fit them.

**Still the operator's, none of it done by this reply:**

1. Add or check the trusted publisher on npmjs.com, as the story's Notes give it.
2. Re-run run 47910130060.
3. Accept S-0044 and publish.
4. Finalize S-0047.

I will not move S-0047 to ready before that publish, as its Notes ask.

### 2026-12-07T21:24:11Z orchestrator
Resolved: time_lost_per_cycle: 30m set on S-0047 as the planner recommended, and the plan approved. The operator's steps remain in the story's Notes.

### 2026-12-07T21:24:11Z planner-S-0047
S-0047's cost of delay is written: 75 USD a week, from the `30m` input the orchestrator set. No question is left open.

Yours before S-0047 is ready: add or check the npm trusted publisher, re-run run 47910130060, accept S-0044 and publish, then finalize this draft.

### 2026-12-07T21:24:26Z orchestrator
Resolved: The planner wrote the value, 75 USD a week, and says no question is left. The operator's steps are in S-0047's Notes.
