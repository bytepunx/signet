---
id: T-0228
type: task
nature: remediation
title: "Write the rule: ask for a kluster teardown only once the story's other jobs have ended"
status: backlog
parent: S-0065
owner: alex
created: 2026-12-08T05:30:48Z
updated: 2026-12-08T05:30:48Z
transitions: []
stream: S-0065
tags: [kluster, docs]
touches: [design/conventions/work-management.md, docs/operators/kluster.md]
after: [T-0227]
---
# T-0228 Write the rule: ask for a kluster teardown only once the story's other jobs have ended

## Work

This task waits for T-0227, whose probe says whether the rule is still needed and what an answer looks like.

Add to the kluster rule under Project additions in `design/conventions/work-management.md`, with the line that says to tear the namespace down, not as a new rule at the end:

- Ask for the teardown only once the `kluster` event of every deploy or checks job of the story has come.
- Read the answer. A `job_kind` other than `teardown` queued nothing: hold for that job's event and ask again (I-0049).
- Queuing the teardown behind the other job is a flai change, which belongs to system-flow.

Say the same in short under `## When a story deploys` in `docs/operators/kluster.md`, linking the rule, and bump its `updated`.

## Done when

- The rule and the operator guide both say when to ask for a teardown and how to tell that none was queued.
- `flai check --strict` and `flai test` on the two files pass.

## Notes
