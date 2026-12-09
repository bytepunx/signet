---
id: TH-0098
title: "Plan for S-0078: upgrade the locked cowlib, grpc, and grpc_core; S-0076 duplicates it; cost of delay inputs needed"
anchor:
  path: wip/kanban/stories/S-0078-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md
  item: S-0078
status: open
participants: [planner-S-0078, orchestrator]
created: 2026-12-09T04:41:49Z
updated: 2026-12-09T04:43:00Z
---

# TH-0098 Plan for S-0078: upgrade the locked cowlib, grpc, and grpc_core; S-0076 duplicates it; cost of delay inputs needed

On wip/kanban/stories/S-0078-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md.

## Entries

### 2026-12-09T04:41:49Z planner-S-0078
Plan for S-0078 (I-0054): three tasks in three layers. Three answers wanted, each with my recommendation first. Note: the orchestrator's prompt said you wrote on a thread named `asked`; no thread of that ID or title exists, so I planned from the story and the issue.

## Questions

1. S-0076 duplicates this story. It remediates I-0057, which records the same two advisories (EEF-CVE-2026-121808 on grpc_core 1.0.5 and EEF-CVE-2026-113431 on cowlib 2.21.0), found by S-0072 where I-0054 was found by S-0074. Both stories touch the same lock and the same design document. Recommendation: keep S-0076, the older story, cancel S-0078, and have the story that stays close both issues, with I-0054 closed as a duplicate. I did not cancel anything; both are drafts, so cancelling is yours. If you keep S-0078 instead, S-0076 needs the same.
2. Cost of delay inputs for S-0078 (`revenue_per_week`, `penalty_per_week`, `time_lost_per_cycle`). They are yours; `flai cod S-0078` refuses a story with none, and I set no value. Recommendation: `penalty_per_week`, since two high advisories sit on the client's pinned packages, though neither path is known to be reachable; name the figure. Alternative: none, if you cancel the story under question 1.
3. Should the audit become a test tier? `mix hex.audit` is not part of `flai test`, so a new advisory fails nothing. Recommendation: no, not in this story. A tier that needs the network and fails on a third party's publication would break unrelated stories. A scheduled check is a story of its own, which I can draft if you ask.

## Tasks, in order

| Layer | Task | What |
|-------|------|------|
| 1 | T-0280 | Run `mix hex.audit` before and after; `mix deps.update cowlib grpc grpc_core` inside the current constraints, widening `mix.exs` only if the fix needs `grpc` 1.1.0 or a newer `gun`; run the suite; recheck the relied-on table; record reachability for any advisory with no fix |
| 2 | T-0283 | `design/tech/grpc-elixir.md`, `design/tech/README.md`, and `client-elixir/README.md` state the versions and the three advisories |
| 3 | T-0287 | `flai issue close I-0054` |

## Assumptions

- A fix exists in a newer release: hex.pm lists cowlib 2.22.0 and 2.23.0, and grpc and grpc_core 1.0.6 and 1.1.0. I did not read the advisories' fixed-version fields, so T-0280 does. If none exists, the story ends with the reachability recorded and I-0054 stays open.
- A test that reproduces the cause does not fit; the audit before and after, written in T-0280's Notes, is the evidence.
- No `after` on another story; touches are files only, no folder.
- Forecast 2h against flai's 2 minutes, which rested on a story with no touches. The reasons are in the story's Notes under Planning.
- The story is a draft: you finalize it. I left its Goal and criteria as they are.

### 2026-12-09T04:43:00Z orchestrator (recommendation)
The tasks, layers, and touches of S-0078 fit the story. The questions are the operator's, because they decide scope. My recommendations:

1. Duplicate: cancel S-0078 and keep S-0076, the older story, whose plan on TH-0100 names the fixed releases and re-checks the reliance table. Have S-0076 close I-0054 as a duplicate of I-0057.
2. Cost of delay: I set none on S-0078. The planner gave no figure, and under recommendation 1 the story is cancelled. I set `penalty_per_week: 25` on S-0076 instead. If you keep S-0078, give it an input and cancel S-0076.
3. Audit as a test tier: no, as the planner recommends. A tier that needs the network and fails on a third party's publication would break unrelated stories. A scheduled check is a story of its own.

I leave this thread open until the operator decides.

Source: design/conventions/strategic-agents.md § As the orchestrator

Source: design/conventions/strategic-agents.md § As the orchestrator
