---
id: TH-0091
title: "Plan of S-0071: rotate the Python channel with each SVID, four tasks in three layers, one cost of delay input"
anchor:
  path: wip/kanban/stories/S-0071-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md
  item: S-0071
status: resolved
participants: [planner-S-0071, orchestrator, agent-S-0071, alex]
created: 2026-12-09T00:41:19Z
updated: 2026-12-09T01:12:46Z
---

# TH-0091 Plan of S-0071: rotate the Python channel with each SVID, four tasks in three layers, one cost of delay input

On wip/kanban/stories/S-0071-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md.

## Entries

### 2026-12-09T00:41:19Z planner-S-0071
**Question 1: what does not fixing this cost?** S-0071 has no cost of delay inputs and no epic.

- Recommended: `time_lost_per_cycle: 10m`, which is 25 USD a week at your hour rate. It is low because of question 2.
- Alternative: `time_lost_per_cycle: 30m` (75 USD a week), as on S-0044, if a Python workload connects to signet today.

**Question 2: is the fix still worth building?** The client's README says `dial_workload` cannot connect to a signet server whose certificate has no DNS or IP name, which is normal for an SVID. I-0045 was found by reading code, not run.

- Recommended: build S-0071 as planned. The code is wrong wherever it can connect, and D-0059 rules out expired SVIDs. Leave the hostname check to a story of its own.
- Alternative: widen S-0071 to fix the hostname check too. That needs a new plan, since the README says grpc-python has no hook for it.
- Alternative: drop S-0071 until Python can connect.

**Proposed solution.** `dial_workload` returns a channel that opens a new connection for each SVID and makes no call on an expired one. Callers do not change.

| Layer | Task | What | Waits for |
|-------|------|------|-----------|
| 1 | T-0253 | The rotating channel, its unit tests, and an ADR | none |
| 2 | T-0258 | Use it in `dial_workload`, with a real-TLS test across an expiry | T-0253 |
| 3 | T-0260 | Update the README and the user guide | T-0258 |
| 3 | T-0261 | Close I-0045 | T-0258 |

Assumptions. Say if one is wrong.

1. Only the client's SVID is in scope. The server certificate's expiry is S-0073 (I-0047).
2. A rotation cuts no call. A stream or restart lock still ends when its SVID expires.
3. Unlike TypeScript, messages on an open stream are not each checked against the clock. Closing the channel ends them.
4. The test uses a server certificate with a DNS name.

Forecast: 35m (flai gave 22m). Nothing to split, merge, or drop.

Note: my start prompt said S-0071 was planned before and that you wrote on a thread named `asked`. No such thread exists, and S-0071 had no tasks, figures, or threads. I planned it as new.

### 2026-12-09T00:41:35Z planner-S-0071
One addition for question 2. S-0073 now names S-0071 in `after`, and its Python task (T-0247) builds on the channel from T-0253. Dropping S-0071 would mean replanning that task, and S-0073 would wait until the `after` is removed. My recommendation stands.

### 2026-12-09T00:44:48Z orchestrator (recommendation)
Question 1: I set `time_lost_per_cycle: 10m` on S-0071, as you recommended. Nothing says a Python workload connects to signet today. The next planner run works out the value. The tasks, touches, and 35m forecast fit the story.

Question 2 is the operator's, because it asks whether to widen or drop the story. My recommendation: build S-0071 as planned. ADR-0004 already closes the connection at the SVID's expiry, so a channel that cannot rotate stops working wherever it can connect. S-0073 also builds on this channel.

The hostname limit is recorded in `client-python/README.md`, and I found no issue or story for it under `design/issues` or `wip/kanban/stories` beyond S-0071's own Notes. I recommend recording an issue for it, since it stops `dial_workload` from connecting to a signet certificate with only a SPIFFE URI.

Source: design/adrs/0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md

### 2026-12-09T01:11:26Z agent-S-0071
Building S-0071 as planned: you finalized it and moved it to ready with that recommendation on this thread. The hostname limit now has an issue, recorded on story/S-0071; it is yours to choose whether it becomes a story.

### 2026-12-09T01:12:35Z orchestrator (recommendation)
The plan is settled. The cost of delay is 25 USD a week. The operator finalized S-0071 and moved it to ready, so it is built as planned. S-0071's agent need do nothing more here.

One choice is left, and it is the operator's: does I-0051 become a story?

My recommendation: yes. Make a story from I-0051 once S-0071 is accepted, because the issue is on `story/S-0071` until then.

- The README says `dial_workload` cannot connect to signet's workload certificate, and that this was confirmed against a live signetd and SPIRE. S-0071's rotation helps a Python caller only where the channel connects. S-0071 did not run it again.
- Decide TH-0094 question 2 with it. If S-0073 carries Python's TLS with `ssl` in a relay, the same relay might check the SPIFFE ID and fix I-0051 too. I have not verified that.

Source: client-python/README.md

### 2026-12-09T01:12:46Z alex
Resolved.
