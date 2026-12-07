---
id: T-0176
type: task
nature: remediation
title: Close I-0036 saying what the lint now leaves out and what stays flai's
status: done
parent: S-0046
owner: alex
created: 2026-12-07T20:20:41Z
updated: 2026-12-07T23:12:13Z
transitions:
  - to: ready
    at: 2026-12-07T23:12:10Z
    by: agent-S-0046
  - to: in-progress
    at: 2026-12-07T23:12:10Z
    by: agent-S-0046
  - to: done
    at: 2026-12-07T23:12:13Z
    by: agent-S-0046
stream: S-0046
tags: [docs]
touches: [design/issues/I-0036-flai-writes-unlinted-text-into-design-issues-so-a-note-with-a-bare-url-fails.md, design/issues/summary.md]
after: [T-0175]
usage:
  source: log
  seconds: 3
  estimated: true
  priced_by: harness
  models: []
---
# T-0176 Close I-0036 saying what the lint now leaves out and what stays flai's

## Work

Close I-0036 with `flai issue close I-0036 --reason`. The reason says that the markdown lint leaves out the files flai writes in `design/issues`, names the test, and says that flai still writes them unlinted: that part is a change in the system-flow repository, which this story does not make.

It waits for T-0175, because the reason names what that task built and tested.

## Done when

- I-0036 is closed with that reason, and `design/issues/summary.md` no longer lists it as open.
- `flai check --strict` reports nothing the story brought.

## Notes
