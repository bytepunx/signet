---
id: T-0261
type: task
nature: remediation
title: Close I-0045 with what fixed it
status: backlog
parent: S-0071
owner: alex
created: 2026-12-09T00:41:01Z
updated: 2026-12-09T00:41:01Z
transitions: []
stream: S-0071
tags: [client-python]
touches: [design/issues/I-0045-the-python-client-fixes-the-svid-at-dial-so-its-channel-stops-working-when.md, design/issues/summary.md]
after: [T-0258]
---
# T-0261 Close I-0045 with what fixed it

## Work

Waits for T-0258, which removes the cause and holds the test that shows it.

Run `flai issue close I-0045 --reason` in the story's worktree, naming the story, the rotating channel, and the test. Say in the reason that the server certificate's expiry is still I-0047's.

## Done when

- I-0045 is closed with that reason, `design/issues/summary.md` is regenerated, and `flai check --strict` passes.

## Notes
