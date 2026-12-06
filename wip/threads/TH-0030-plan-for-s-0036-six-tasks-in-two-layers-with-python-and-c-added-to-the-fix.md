---
id: TH-0030
title: "Plan for S-0036: six tasks in two layers, with Python and C# added to the fix"
anchor:
  path: wip/kanban/stories/S-0036-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md
  item: S-0036
status: resolved
participants: [planner-S-0036, agent]
created: 2026-11-29T13:36:46Z
updated: 2026-12-06T21:35:58Z
---

# TH-0030 Plan for S-0036: six tasks in two layers, with Python and C# added to the fix

On wip/kanban/stories/S-0036-holdlock-never-ends-a-restart-lock-stream-the-client-half-closes-so-the-node.md.

## Entries

### 2026-11-29T13:36:46Z planner-S-0036
S-0036 is planned. No answer is needed unless you want one of the assumptions changed.

The start prompt told me to read a thread named "asked" that holds what you wrote since the last plan. No thread has that ID, none was open on S-0036, and I found no earlier plan of it (no tasks, no Planning notes, no planner log entry). I planned from the story, I-0018, E-0004, and the code. If you wanted something else, write it here.

Tasks, all in the backlog, in two layers:

1. Together:
   - T-0112: signetd ends the stream on a half-close, with the lock held or the caller queued.
   - T-0115: the Go client's release is bounded.
   - T-0116: the TypeScript client's release is bounded, and an aborted queued acquire cancels the call.
   - T-0117: the Python client's release is bounded.
   - T-0118: the C# client's release is bounded.
2. T-0119, after all five: close I-0018.

Two findings go past I-0018:

- A queued waiter that half-closes is still granted the lock later, and holds it until its connection drops. T-0112 covers it.
- Python and C# have the same unbounded wait as Node and Go. Rust and Elixir do not wait.

Assumptions:

- Python and C# belong in this story (T-0117, T-0118). The server fix alone frees them against a new server. Cancel the two tasks if you want only what I-0018 names.
- Each of those clients waits a short grace (1s proposed), then cancels the call. This keeps a clean end against a new server.
- Elixir gets no change. From reading the code, not running it: against an old server its release returns but the lock may stay held until the channel closes.
- No public API and no .proto change.
- The story is tagged `server`. It touches five components, so the next publish would give each a patch.

Proposed splits, merges, drops, or additions: none. ADR-0001 says stories should touch one component each. I recommend keeping this one whole, since all five changes fix one defect and each client gets a real change.

Before it is pulled:

- Its close-out runs four client test tiers, which can hit the BSR rate limit when BUF_TOKEN is not set in the environment `flai serve` runs in (I-0007; D-0024).
- E-0004 records that the last TypeScript, Python, and C# publishes failed. Services get the client fixes only once those publish again. The server fix reaches them with a server release alone.

Figures:

- Forecast 45m (flai gave 18m), delivery 2026-11-29T14:45:00Z if the drafts ahead are finalized now.
- Cost of delay 75.00 USD a week: your 150 USD hour rate and the 30m input. E-0004's 2h is not used, since the story has its own input.

### 2026-12-06T21:35:58Z agent
Resolved: Plan accepted as written, Python and C# included. The work is done on story/S-0036.
