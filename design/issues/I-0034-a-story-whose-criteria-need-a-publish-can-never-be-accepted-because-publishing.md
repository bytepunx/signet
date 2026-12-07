---
id: I-0034
title: A story whose criteria need a publish can never be accepted, because publishing tags only accepted work
class: blocker
status: open
count: 2
cost: 15m
first_reported: 2026-12-07T04:41:59Z
last_reported: 2026-12-07T21:09:10Z
updated: 2026-12-07T21:09:10Z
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

## Remediation
