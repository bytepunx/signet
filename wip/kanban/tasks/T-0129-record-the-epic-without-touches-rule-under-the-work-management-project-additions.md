---
id: T-0129
type: task
nature: remediation
title: Record the epic-without-touches rule under the work-management project additions
status: backlog
parent: S-0026
owner: alex
created: 2026-12-06T08:31:21Z
updated: 2026-12-06T08:31:21Z
transitions: []
stream: S-0026
tags: [docs]
touches: [design/conventions/work-management.md]
after: [T-0127]
---
# T-0129 Record the epic-without-touches rule under the work-management project additions

## Work

This task waits for T-0127, whose Notes say whether the defect still reproduces. Skip the edit and say so in this task's Notes when it does not.

When it does, add one rule below `## Project additions` in `design/conventions/work-management.md`: an epic takes no touches, since touches belong to stories and tasks; create an epic without them, and when `item_new` or `flai epic new` refuses with `doc.topic` findings that name documents the epic does not touch, retry without touches and read the finding the retry gives. Name I-0001 in the rule. Bump `updated` in the front matter. Keep it to the rule: the defect itself is flai's and is not described again here.

## Done when

- The project additions of `design/conventions/work-management.md` hold the rule, or this task's Notes say T-0127 found nothing to record.
- `flai check --strict` and the markdown lint report nothing new for the file.

## Notes
