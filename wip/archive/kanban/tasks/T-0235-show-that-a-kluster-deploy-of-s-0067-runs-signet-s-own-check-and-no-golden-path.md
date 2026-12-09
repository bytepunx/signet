---
id: T-0235
type: task
nature: remediation
title: Show that a kluster deploy of S-0067 runs signet's own check and no golden-path
status: done
parent: S-0067
owner: alex
created: 2026-12-09T00:38:52Z
updated: 2026-12-09T00:47:40Z
transitions:
  - to: ready
    at: 2026-12-09T00:42:47Z
    by: agent-S-0067
  - to: in-progress
    at: 2026-12-09T00:42:48Z
    by: agent-S-0067
  - to: done
    at: 2026-12-09T00:47:40Z
    by: agent-S-0067
stream: S-0067
tags: [kluster]
usage:
  source: log
  seconds: 292
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 59
      output: 9135
      cache_read: 4038391
      cache_write: 107194
      cost: 0.9241
---
# T-0235 Show that a kluster deploy of S-0067 runs signet's own check and no golden-path

## Work

First layer: it waits for no task and changes no file.

- Run `flai serve checks show` from the main checkout. It should name the manifest's `checks:`, which is `kluster`, and no `golden-path`.
- Run `scripts/kluster-needed.sh`. It is expected to exit 1. Ask for the deploy anyway: the story's first criterion can only be verified against a running system.
- Ask for one deploy with `flai kluster deploy S-0067 --job`, and wait for its `kluster` event, and that of any checks job.
- Read which checks the job ran, and their outcome, with `item_get` on the story and in the job's log.
- Once every job of the story has ended, ask for the teardown with `flai kluster teardown S-0067 --job`.
- If signet's `kluster` check itself fails, that is not I-0043's cause. Record it as its own issue and say so on a thread.
- No test goes into signet. The cause was in how flai picked the list of checks, which is flai's code.

## Done when

- The deploy job of `s-0067` ran signet's `kluster` check and no `golden-path`.
- This task's Notes give the job ID, the commit, the checks that ran, and their outcome.
- The namespace is torn down.

## Notes

Observed on 2026-12-09:

- `flai serve checks show`, run in the worktree, names signet's main checkout, the manifest's `checks:` (`kluster`), and no `golden-path`. The `checks` action is on.
- Deploy job `S-0067-deploy-20261209T004313Z` deployed `s-0067` at `ebce1c79b03e` and passed.
- Its checks ran one command, `kluster` (`scripts/kluster-checks.sh`), which passed all five steps. The log is `.flai-cache/checks/S-0067-20261209T004623Z.log`.
- Teardown job `S-0067-teardown-20261209T004646Z` passed. `flai kluster deployments` then listed no story namespace.
- `flai serve journal` holds one earlier checks run for signet since 2026-12-08: S-0054's, which failed at `golden-path`. S-0066's three deploys, made while the action was off, record none.
