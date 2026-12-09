---
id: T-0305
type: task
nature: remediation
title: Point the rule at the guard and close I-0060 saying what stays flai's
status: done
parent: S-0082
owner: alex
created: 2026-12-09T18:26:15Z
updated: 2026-12-09T18:38:58Z
transitions:
  - to: ready
    at: 2026-12-09T18:38:46Z
    by: agent-S-0082
  - to: in-progress
    at: 2026-12-09T18:38:47Z
    by: agent-S-0082
  - to: done
    at: 2026-12-09T18:38:58Z
    by: agent-S-0082
stream: S-0082
tags: [docs, issues, conventions]
touches: [design/conventions/work-management.md, design/issues/I-0060-each-send-back-from-review-appends-a-line-to-the-end-of-the-story-file-s-notes.md, design/issues/summary.md]
after: [T-0303]
usage:
  source: log
  seconds: 11
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 4
      output: 971
      cache_read: 264390
      cache_write: 5875
      cost: 0.0597
---
# T-0305 Point the rule at the guard and close I-0060 saying what stays flai's

## Work

In the rule that begins `Never add text at the end of your own story file (I-0060)` in `design/conventions/work-management.md`, below the marker, say that the `story-file-tail` tier of the story's close-out now stops a branch that changes the end of its story file, and name `scripts/check-story-tail.sh`. Keep the rule's own text and its line `What stays flai's: ...` for system-flow's S-0922, and keep `Remove this rule once flai does both.` Bump `updated`. Edit directly, not by appending after the last rule's end in another place, since the file merges by union (ADR-0005).

Then run `flai issue close I-0060 --reason "<reason>"` in the story's worktree. The reason says that a branch's own text at the end of its story file is now stopped at the close-out by `scripts/check-story-tail.sh`, with `scripts/test-story-file-merge.sh` reproducing the conflict; that flai's own send-back line at the end of Notes, and its commit after the acceptance's, stay with system-flow's S-0922; and that the project keeps the rule until S-0922 ships and the project upgrades flai. This waits for T-0303 so that the reason names tiers that exist. Tick the story's criteria with `criteria_tick` once each is verified.

## Done when

- The rule names the tier and the script, and keeps what stays flai's.
- `flai issue close I-0060` has run with that reason, and `design/issues/summary.md` shows it closed.
- `flai check --strict` and the markdown lint are clean.

## Notes
