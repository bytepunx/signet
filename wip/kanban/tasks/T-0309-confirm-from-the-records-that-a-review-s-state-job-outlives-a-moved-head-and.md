---
id: T-0309
type: task
nature: research
title: Confirm from the records that a review's state job outlives a moved head, and what ends it
status: done
parent: S-0083
owner: alex
created: 2026-12-10T20:39:40Z
updated: 2026-12-10T20:44:43Z
transitions:
  - to: ready
    at: 2026-12-10T20:41:15Z
    by: agent-S-0083
  - to: in-progress
    at: 2026-12-10T20:41:15Z
    by: agent-S-0083
  - to: done
    at: 2026-12-10T20:44:43Z
    by: agent-S-0083
stream: S-0083
tags: [flai, review]
usage:
  source: log
  seconds: 208
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 40
      output: 10629
      cache_read: 2832743
      cache_write: 85034
      cost: 0.7298
---
# T-0309 Confirm from the records that a review's state job outlives a moved head, and what ends it

## Work

This task waits for none. It settles what the next task's rule and runbook may say. It is also the reproduction criterion 1 asks for: the behaviour is flai's, and no test tier here covers flai (D-0045).

The story's agent works this task itself, reading only.

1. Note the installed version with `flai version`. It was 1.115.54 when the story was planned.
2. Read I-0055's instance, `wip/archive/agents/S-0069.md` under `## Decisions`, and the send-back lines at the end of S-0069's archived story file: what moved the head after the move to review, what waited, what `flai stream sync` answered, and what ended the job.
3. Read TH-0114 and the end of S-0079's archived story file and narrative. alex sent S-0079 back by hand to end a review-entry job that waited for a deploy at a head the branch no longer had. I-0055 does not record this. Find what moved that head, or say that the record cannot say.
4. Find whether the installed flai still does this, from its help, its release notes, or its source where it can be read. Say which of these the answer rests on. Do not move a story to review only to try it.
5. Note what ends the job, who may do it, and with which command.

If a flai release already takes the deploy at the later head, or ends the job when the head moves, flai has fixed the defect. Cancel the task that writes the rule, and close I-0055 naming the release, as D-0045 does.

## Done when

- This task's `## Notes` hold the flai version, what the two records show, and whether the installed flai still does it, with what that rests on.
- They say what moves a story's head after its move to review, as far as the records show, and what ends the waiting job.
- Nothing outside this task's Notes is changed.

## Notes

**Result: flai 1.115.46 fixed the defect. The installed flai, 1.115.54 (commit fb37bbcd8), has the fix, and the running `flai serve` is 1.115.54.**

What the records show:

| Story | Job | What moved the head after the move to review | What ended the job |
|-------|-----|----------------------------------------------|--------------------|
| S-0069 | S-0069-20261209T011938Z, waiting at caec3e5 | the agent's own commit, 83b101d, an issue's record. `flai stream sync` was refused while the job ran | the agent moved the story back to in-progress at 01:27:04Z. The job ended, failed, at 01:27:11Z |
| S-0079 | S-0079-20261209T172404Z, waiting at 90fea69 | the branch's commits were replayed on the same base at 17:25:30Z to 17:25:37Z, and 77498de was added at 17:29:19Z. `flai serve`'s journal shows no job that did it, and the records do not say who did. A pending upgrade held the deploy | alex moved the story back at 18:01:44Z (TH-0114). The job ended, failed, at 18:01:46Z |

So before the fix a move back to in-progress, by the agent or the operator, ended the job.

The fix, read from flai's source in system-flow:

- Commit 161d87cf5 (system-flow S-0923), first released in `flai/v1.115.46`, published 2026-12-09T20:20Z, after both cases.
- A state job's cluster step now reads the branch's head at each poll. When the branch has moved off the head it waits at, rewritten or fast-forwarded, the job ends as `head moved`, sends nothing back, opens no thread, and the next look starts a job for the same entry at the new head.
- Commit 0b492a0fe of the same story also lets an upgrade's drain start a kluster job a running state job waits on, which is what held S-0079's deploy.

Reproduction, with flai's own test `TestAStateJobWhoseBranchMovesEndsAndOneStartsAtTheNewHead` on a copy of `flai/` at fb37bbcd8, run through `flai test` in a scratch repository under the worktree's `bin/S-0083/`, removed afterwards:

| Copy | Result |
|------|--------|
| as installed | passed |
| with the moved-head check removed from `awaitKluster` in `internal/serve/statejob.go` | failed: timed out after 1m, the job still waiting in `awaitKluster` |

Not seen live: `flai serve`'s journal holds no job that ended as `head moved` yet.
