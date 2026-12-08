---
id: T-0196
type: task
nature: remediation
title: Write the rule that no criterion needs a publish, and that its follow-up story stays a draft until the publish is out
status: done
parent: S-0062
owner: alex
created: 2026-12-07T23:54:54Z
updated: 2026-12-08T03:14:42Z
transitions:
  - to: ready
    at: 2026-12-08T03:13:41Z
    by: agent-S-0062
  - to: in-progress
    at: 2026-12-08T03:13:41Z
    by: agent-S-0062
  - to: done
    at: 2026-12-08T03:14:42Z
    by: agent-S-0062
stream: S-0062
tags: [release, planning]
touches: [design/conventions/work-management.md, design/system/release.md, docs/operators/release.md]
usage:
  source: log
  seconds: 61
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 16
      output: 4400
      cache_read: 947323
      cache_write: 33587
      cost: 0.269
---
# T-0196 Write the rule that no criterion needs a publish, and that its follow-up story stays a draft until the publish is out

## Work

Waits for no task.

Add to the project additions of `design/conventions/work-management.md`, below the marker, the rule the planner, the orchestrator, and a story's agent all read. Start from D-0053 and the three instances of I-0034:

- A story's acceptance criteria are ones it can meet before acceptance. None needs a release tag, an artifact on a registry, or a workflow run that only a push of `main` starts. Check the packaging without publishing instead.
- This covers the stock criterion of a story made from an issue, when the issue's cause shows only after a publish.
- What only a publish can show goes in a follow-up story, with `after` on the story that makes the change and, in its Notes, the publish it waits for.
- `after` clears when that story is done, not when it is published. So the follow-up stays a draft until the publish is out: nobody finalizes it or makes it ready before then.
- Whoever plans or pulls a story with such a criterion asks on a thread, before work starts, to move it, and proposes the wording.

Say in `design/system/release.md`, under the flow, why the rule exists: `flai accept` refuses an unticked criterion and `flai release --pending` tags only accepted work. Link the convention rather than copy it.

Add to the publish steps of `docs/operators/release.md` what the operator does after a publish: finalize each follow-up story that waited for it, and not before.

Bump `updated` in each file.

## Done when

- The project additions of `design/conventions/work-management.md` hold the rule, and `flai prime --role plan` and `--role orchestrate` print it.
- `design/system/release.md` and `docs/operators/release.md` say their part and link the rule or the design.
- `flai test` on the three files passes.

## Notes
