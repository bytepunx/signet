---
id: T-0278
type: task
nature: research
title: Find from S-0074's record what ended the agent while its jobs were held, and which replies keep it waiting
status: done
parent: S-0079
owner: alex
created: 2026-12-09T04:41:16Z
updated: 2026-12-09T09:30:27Z
transitions:
  - to: ready
    at: 2026-12-09T09:30:19Z
    by: agent-S-0079
  - to: in-progress
    at: 2026-12-09T09:30:19Z
    by: agent-S-0079
  - to: done
    at: 2026-12-09T09:30:27Z
    by: agent-S-0079
stream: S-0079
tags: [flai, wait-for-events]
usage:
  source: log
  seconds: 8
  estimated: true
  priced_by: harness
  models: []
---
# T-0278 Find from S-0074's record what ended the agent while its jobs were held, and which replies keep it waiting

## Work

This task waits for none. It settles what the next task's rule may say. It is also the reproduction criterion 1 asks for: the behaviour is flai's, and no test tier here covers flai (D-0045). A held answer comes only while `flai serve` upgrades, which a story's agent cannot cause, so the reproduction is the record of the run that met it.

The story's agent works this task itself, reading only.

1. Note the installed version with `flai version`. I-0056 saw the held answers at flai 1.115.28.
2. Read the instance in I-0056 and the narrative `wip/archive/agents/S-0074.md` or `wip/agents/S-0074.md`, whichever exists: its log lines on `verify`, `kluster_deploy`, and the `wait_for_events` answer `end: true`.
3. Read MS-0036 and MS-0040 with `flai message show`, and find which entries made each await the other story rather than neither: the `notice` entries `task_done` sent, and the entry the story's agent wrote last.
4. Read the `wait_for_events` description in the MCP tool list for when it answers `end: true`: a question of the agent's own open to the designer, or a conversation awaiting the other story's reply, with no conversation awaiting its own reply and no task in progress. Note that a pending close-out or deploy job is not among its conditions.
5. Settle what keeps the agent waiting: whether a `settled` reply of the story's own on each conversation that awaits the other story, written before the wait, leaves `wait_for_events` waiting for the `verified` and `kluster` events. The reading of the description and of MS-0036's entries decides it. When it cannot be decided from the record, say so.
6. Note what the agent can do when the answer is `end: true` with a job pending: which narrative text `stream_state` should carry, and who restarts the story's agent.

If flai's `wait_for_events` already counts a pending job as a reason to wait, flai has fixed the defect. Cancel the task that writes the rule, and close I-0056 naming the release, as D-0045 does.

## Done when

- This task's `## Notes` hold the flai version, the lines of the record that show what ended the agent, and the conditions of the description.
- They say whether a settled reply keeps the agent waiting, or that the record cannot say.
- They say what a story's agent writes in its narrative when it is ended with a job pending, and who restarts it.
- Nothing outside this task's Notes is changed.

## Notes

Read-only research, worked by the story's agent.

**Version.** `flai version` here: 1.115.32. I-0056's instance saw the held answers at 1.115.28.

**What ended the agent (record).**

- `wip/archive/agents/S-0074.md`, 2026-12-09T01:28:02Z: "Session ended on wait_for_events end: true (MS-0036, MS-0040). Close-out and kluster deploy held for flai serve's upgrade; neither has run. S-0074 stays in progress."
- MS-0040's last entry before it was S-0074's own `notice` at 01:26:46Z (T-0271), awaiting S-0071. MS-0036's entries show S-0072's `settled` reply at 01:21:07Z after S-0074's last notice there, so by the entries MS-0036 awaited neither story at 01:28; the session's own note names both, and the record cannot say which conversation made the answer `end: true`.
- The agent ran again at 01:39:09Z (a commit), 11 minutes later, after S-0071's plain (not settled) reply on MS-0040 at 01:38:50Z. So a plain reply of the other story's agent started the ended agent again. No settled reply of the other story's agent preceded a restart in the record: S-0071's `settled` at 01:41:30Z came when the agent was running.

**Conditions of `wait_for_events`** (its tool description): for a story's agent flai serve started, it answers `end: true` at once when the story has a question of its own open to the designer or a conversation awaiting the other story's reply, no conversation awaiting its own reply, and no task in progress. A pending close-out (`verify`) or `kluster_deploy` job is not among the conditions. The description says flai serve starts the agent again "when the question is answered, the reply comes, or a new message to its story comes"; it says a settled reply owes no reply, and does not say whether one starts an ended agent.

**Does a settled reply keep the agent waiting?** The record cannot say. By the description, a conversation awaits the other story while the last entry is the story's own and is not `settled` (ADR-0154: a settled reply leaves the conversation awaiting neither story). So a `settled` reply of the story's own on each conversation whose last entry is its notice should leave the end condition false, and `wait_for_events` should wait for the `verified` and `kluster` events. This is inferred from the description, not shown by a run. No held request was run here.

**When the answer is `end: true` with a job pending.** The agent writes `stream_state` Current state naming each pending job (close-out, kluster deploy) and that it is asked for again, and Next steps beginning with asking for it again; then ends. flai serve starts it again on a reply or a new message to the story (S-0074 restarted 11 minutes later on S-0071's reply); otherwise the story sits in progress until the operator restarts the agent.

**flai's fix.** The installed flai does not count a pending job as a reason to wait, so T-0281's rule is needed. The defect stays flai's.
