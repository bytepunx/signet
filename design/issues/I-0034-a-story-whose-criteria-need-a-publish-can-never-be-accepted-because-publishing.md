---
id: I-0034
title: A story whose criteria need a publish can never be accepted, because publishing tags only accepted work
class: blocker
status: closed
count: 3
cost: 13m
first_reported: 2026-12-07T04:41:59Z
last_reported: 2026-12-07T21:28:34Z
updated: 2026-12-08T03:15:08Z
---

# I-0034 A story whose criteria need a publish can never be accepted, because publishing tags only accepted work

## Description
A story whose criteria need a publish can never be accepted, because publishing tags only accepted work

## Instances

### 2026-12-07T04:41:59Z
Story: S-0042.
S-0042's criteria 1 and 2 ask for the five clients to publish and be on their registries. `flai accept` refuses a story with an unticked criterion, and `flai release` tags only accepted stories from `main`, so neither criterion can be met before acceptance. The story went to review with both unticked and the operator sent it back on 2026-12-07 with the reason `criteria` (TH-0057). Nothing warned of this when the story was made ready or planned. A criterion about a published artifact belongs in a follow-up story that waits for the publish.

### 2026-12-07T21:09:10Z
Story: S-0044.
S-0044's criterion 2 asks that a `client-typescript` release carries the change. It went to review with the criterion unticked, and the operator sent it back on 2026-12-07 with the reason that criteria are unmet (TH-0063). TH-0058 had recommended dropping the clause before the work started, and nothing made the criterion get settled.

### 2026-12-07T21:28:34Z
Story: S-0047.
S-0047, whose first criterion needs a publish, was made ready 14 seconds after S-0044 was accepted and before any publish, although its Notes ask to wait for one. `after:` holds a story only until the other is done, not until it is published, so nothing held it. Its agent started, found npm still serving 0.9.0, and had to stop and ask.

## Remediation

Story S-0062 remediates this issue, created from it at 2026-12-07T23:52:35Z.
Closed 2026-12-08T03:15:08Z: Fixed by S-0062: the project additions of design/conventions/work-management.md now say no acceptance criterion needs a publish, and that what only a publish can show goes in a follow-up story that stays a draft until the publish is out. The rule is written, not enforced: flai still neither warns of such a criterion nor holds after until a publish.
