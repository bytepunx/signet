---
id: T-0172
type: task
nature: remediation
title: Run the check job's steps on the branch and close I-0033
status: done
parent: S-0045
owner: alex
created: 2026-12-07T19:15:36Z
updated: 2026-12-07T20:02:20Z
transitions:
  - to: ready
    at: 2026-12-07T20:01:29Z
    by: agent-S-0045
  - to: in-progress
    at: 2026-12-07T20:01:29Z
    by: agent-S-0045
  - to: done
    at: 2026-12-07T20:02:20Z
    by: agent-S-0045
stream: S-0045
tags: [ci]
touches: [design/issues/I-0033-the-system-flow-check-fails-on-every-push-to-main-on-markdown-lint-in-two-issue.md, design/issues/summary.md]
after: [T-0171]
usage:
  source: log
  seconds: 51
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 14
      output: 4635
      cache_read: 767261
      cache_write: 24454
      cost: 0.2124
---
# T-0172 Run the check job's steps on the branch and close I-0033

## Work

- In the story's worktree, run each step `system-flow-check.yml` runs, in its order, ending with `flai check --strict`. None after the lint has run in CI since the lint began to fail.
- A step that fails for a cause I-0033 does not describe is not this story's to fix: record it with `flai issue new` or `flai issue bump`, or name it on the story's thread. On 2026-12-07 `flai check --strict` exited 1 on `issues.no-story` for I-0003, I-0013, and I-0016, which only the operator clears.
- Close the issue with `flai issue close I-0033 --reason`, naming the two files fixed, the lint now in `test.sh`, and the job's later steps.
- Do not wait for a run on GitHub: the branch reaches it only after acceptance and a publish (I-0034).

Waits for T-0171, since the steps and the reason are those of the finished workflow.

## Done when

- The narrative records what each step of the job answered on the branch.
- I-0033 is closed and `design/issues/summary.md` no longer lists it.

## Notes
