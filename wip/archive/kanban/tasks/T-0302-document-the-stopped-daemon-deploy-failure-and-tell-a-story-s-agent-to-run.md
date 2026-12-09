---
id: T-0302
type: task
nature: remediation
title: Document the stopped-daemon deploy failure and tell a story's agent to run kluster-ready.sh before review
status: done
parent: S-0081
owner: alex
created: 2026-12-09T18:26:02Z
updated: 2026-12-09T18:37:18Z
transitions:
  - to: ready
    at: 2026-12-09T18:36:55Z
    by: agent-S-0081
  - to: in-progress
    at: 2026-12-09T18:36:56Z
    by: agent-S-0081
  - to: done
    at: 2026-12-09T18:37:18Z
    by: agent-S-0081
stream: S-0081
tags: [docs, kluster]
touches: [docs/operators/kluster.md, design/conventions/work-management.md]
after: [T-0300]
usage:
  source: log
  seconds: 22
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 1118
      cache_read: 252506
      cache_write: 10042
      cost: 0.0766
---
# T-0302 Document the stopped-daemon deploy failure and tell a story's agent to run kluster-ready.sh before review

## Work

This task waits for T-0300: it describes the script that task writes, its exits and its output.

In `docs/operators/kluster.md`:

- Add a runbook section, "When the Docker daemon is down at a deploy", after "When kubectl does not trust the API certificate". It gives the symptom (flai serve's deploy fails at the `up` step with `Cannot connect to the Docker daemon at unix:///var/run/docker.sock`, with no exit code and no log, and sends the story back to in-progress on a thread), the cause (flai runs `kluster status` before any of this project's scripts, so no script here can see or stop it; the story's change is not the cause), and the remedy for the operator: start the daemon, run `scripts/kluster-ready.sh` or `flai kluster status`, and let the story go back to review, where flai serve deploys it again and resolves the thread. Say that the failed attempt may leave a Helm release pending in the namespace, and that a redeploy then fails with `another operation (install/upgrade/rollback) is in progress`: tear the namespace down with `flai kluster teardown S-nnnn` and deploy again, as [D-0075](../../design/digest/D-0075-flai-serve-could-not-deploy-s-0080-into-its-kluster-namespace-tear-down.md) records.
- Add `scripts/kluster-ready.sh` to the "When a story deploys" part: what it answers, its three exits in a table as `kluster-needed.sh`'s are, and that it concerns the deploy flai serve makes on the move to review, which happens for a story that needs none.
- Say plainly what stays flai's: that a deploy of a story that needs none still sends it back when the daemon is down, and that skipping it, or telling a daemon that is down from a cluster that failed, is a change to flai that belongs to system-flow.
- Bump `updated`.

In `design/conventions/work-management.md`, below the marker, add a project rule: before moving a story to review, run `scripts/kluster-ready.sh` in the story's worktree, whatever `scripts/kluster-needed.sh` answered. On exit 0, go on. On exit 1, the daemon or the cluster is down for the host's own reasons: open a thread on the story naming the output and asking the operator to start it, hold for the answer, then run it again before moving to review. On exit 2, fix what it names. Link the runbook. Bump `updated`.

## Done when

- `docs/operators/kluster.md` has the runbook section, the `kluster-ready.sh` entry with its exits, and the statement of what stays flai's.
- `design/conventions/work-management.md` has the rule below the marker, linking the runbook.
- Both files' `updated` is today's date.
- `scripts/lint-md.sh` and `flai check --strict` are clean.

## Notes
